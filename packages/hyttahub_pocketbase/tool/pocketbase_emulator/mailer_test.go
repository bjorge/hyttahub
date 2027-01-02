package main

import (
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"regexp"
	"strings"
	"testing"
	"time"

	"ganigeorgiev.com/pocketbase/pocketbase/apis"
	"ganigeorgiev.com/pocketbase/pocketbase/core"
	"ganigeorgiev.com/pocketbase/pocketbase/tests"
)

func TestConfigureMailerFromEnv(t *testing.T) {
	testApp, err := tests.NewTestApp(t.TempDir())
	if err != nil {
		t.Fatal(err)
	}
	defer testApp.Cleanup()

	// 1. Passing SMTP_* env vars enables SMTP (works in both dev and prod)
	t.Setenv("SMTP_HOST", "smtp.resend.com")
	t.Setenv("SMTP_PORT", "465")
	t.Setenv("SMTP_USERNAME", "resend")
	t.Setenv("SMTP_PASSWORD", "re_secret_123")
	t.Setenv("SMTP_SENDER_ADDRESS", "auth@example.com")
	t.Setenv("SMTP_SENDER_NAME", "HyttaHub Auth")

	if err := configureMailer(testApp, true); err != nil {
		t.Fatalf("configureMailer with env failed: %v", err)
	}

	s := testApp.Settings()
	if !s.SMTP.Enabled || s.SMTP.Host != "smtp.resend.com" || s.SMTP.Port != 465 || !s.SMTP.TLS {
		t.Fatalf("unexpected SMTP config: %+v", s.SMTP)
	}
	if s.SMTP.Username != "resend" || s.SMTP.Password != "re_secret_123" {
		t.Fatalf("unexpected SMTP credentials: user=%q", s.SMTP.Username)
	}
	if s.Meta.SenderAddress != "auth@example.com" || s.Meta.SenderName != "HyttaHub Auth" || s.Meta.AppName != DefaultAppName {
		t.Fatalf("unexpected Meta config: %+v", s.Meta)
	}

	// 2. Port 587 defaults TLS to false (STARTTLS)
	t.Setenv("SMTP_PORT", "587")
	t.Setenv("SMTP_TLS", "")
	if err := configureMailer(testApp, false); err != nil {
		t.Fatalf("configureMailer port 587 failed: %v", err)
	}
	if testApp.Settings().SMTP.Port != 587 || testApp.Settings().SMTP.TLS {
		t.Fatalf("expected port 587 with TLS=false, got port=%d tls=%v", testApp.Settings().SMTP.Port, testApp.Settings().SMTP.TLS)
	}

	// 3. Production without SMTP_HOST preserves existing SMTP settings
	t.Setenv("SMTP_HOST", "")
	if err := configureMailer(testApp, false); err != nil {
		t.Fatalf("configureMailer prod without env failed: %v", err)
	}
	if !testApp.Settings().SMTP.Enabled {
		t.Fatalf("expected prod without SMTP_HOST to preserve existing SMTP.Enabled=true")
	}

	// 4. Dev mode without SMTP_HOST disables SMTP so dev log mailer is used
	if err := configureMailer(testApp, true); err != nil {
		t.Fatalf("configureMailer dev without env failed: %v", err)
	}
	if testApp.Settings().SMTP.Enabled {
		t.Fatalf("expected dev mode without SMTP_HOST to disable SMTP")
	}
}

func TestDevMailerAllowsEndToEndRequestAndVerifyOTP(t *testing.T) {
	testApp, err := tests.NewTestApp(t.TempDir())
	if err != nil {
		t.Fatal(err)
	}
	defer testApp.Cleanup()

	t.Setenv("SMTP_HOST", "")
	if err := configureMailer(testApp, true); err != nil {
		t.Fatalf("configureMailer dev failed: %v", err)
	}

	capturedCh := make(chan string, 1)
	registerAuthHooks(testApp)
	registerDevMailerHookWithCheck(testApp, func() bool { return true }, func(e *core.MailerEvent) {
		capturedCh <- e.Message.HTML
	})

	usersCol, err := testApp.FindCollectionByNameOrId(ColUsers)
	if err != nil {
		t.Fatalf("find users: %v", err)
	}
	u := core.NewRecord(usersCol)
	u.SetEmail("otpdev@example.com")
	u.SetRandomPassword()
	if err := testApp.Save(u); err != nil {
		t.Fatalf("save user: %v", err)
	}

	router, err := apis.NewRouter(testApp)
	if err != nil {
		t.Fatalf("new router: %v", err)
	}
	registerAuthRoutesWithConfig(&core.ServeEvent{App: testApp, Router: router}, func() bool { return true }, nil)

	mux, err := router.BuildMux()
	if err != nil {
		t.Fatalf("build mux: %v", err)
	}

	// 1. Request OTP via real API endpoint
	req := httptest.NewRequest(http.MethodPost, "/api/collections/users/request-otp", strings.NewReader(`{"email":"otpdev@example.com"}`))
	req.Header.Set("Content-Type", "application/json")
	rec := httptest.NewRecorder()
	mux.ServeHTTP(rec, req)
	if rec.Code != http.StatusOK {
		t.Fatalf("request-otp status = %d, body = %s", rec.Code, rec.Body.String())
	}

	var otpResp struct {
		OtpID string `json:"otpId"`
	}
	if err := json.Unmarshal(rec.Body.Bytes(), &otpResp); err != nil || otpResp.OtpID == "" {
		t.Fatalf("expected otpId in response, got %s", rec.Body.String())
	}

	// 2. Wait for PocketBase's async FireAndForget mailer goroutine to intercept the email
	var capturedHTML string
	select {
	case capturedHTML = <-capturedCh:
	case <-time.After(3 * time.Second):
		t.Fatalf("timed out waiting for dev mailer hook to intercept OTP email")
	}

	re := regexp.MustCompile(`<strong>(\d+)</strong>`)
	match := re.FindStringSubmatch(capturedHTML)
	if len(match) != 2 {
		t.Fatalf("expected OTP code in intercepted email HTML, got: %q", capturedHTML)
	}
	code := match[1]

	// Wait briefly for the FireAndForget goroutine to finish updating sentTo on _otps
	deadline := time.Now().Add(2 * time.Second)
	for time.Now().Before(deadline) {
		if rec, err := testApp.FindRecordById(core.CollectionNameOTPs, otpResp.OtpID); err == nil && rec.GetString("sentTo") != "" {
			break
		}
		time.Sleep(10 * time.Millisecond)
	}

	// 3. Submit the intercepted OTP code via auth-with-otp
	authBody := `{"otpId":"` + otpResp.OtpID + `","password":"` + code + `"}`
	req = httptest.NewRequest(http.MethodPost, "/api/collections/users/auth-with-otp", strings.NewReader(authBody))
	req.Header.Set("Content-Type", "application/json")
	rec = httptest.NewRecorder()
	mux.ServeHTTP(rec, req)
	if rec.Code != http.StatusOK {
		t.Fatalf("auth-with-otp with dev OTP status = %d, body = %s", rec.Code, rec.Body.String())
	}

	var authResp struct {
		Token  string `json:"token"`
		Record struct {
			Email    string `json:"email"`
			Verified bool   `json:"verified"`
		} `json:"record"`
	}
	if err := json.Unmarshal(rec.Body.Bytes(), &authResp); err != nil {
		t.Fatalf("decode auth-with-otp: %v", err)
	}
	if authResp.Token == "" || !authResp.Record.Verified {
		t.Fatalf("expected token and verified=true after OTP auth, got %+v", authResp)
	}

	var hasCookie bool
	for _, c := range rec.Result().Cookies() {
		if c.Name == AuthCookieName && c.Value != "" && c.HttpOnly {
			hasCookie = true
			break
		}
	}
	if !hasCookie {
		t.Fatalf("expected HttpOnly %s cookie after dev OTP verification", AuthCookieName)
	}
}
