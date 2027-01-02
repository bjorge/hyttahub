package main

import (
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"

	"ganigeorgiev.com/pocketbase/pocketbase/apis"
	"ganigeorgiev.com/pocketbase/pocketbase/core"
	"ganigeorgiev.com/pocketbase/pocketbase/tests"
)

func TestUsersOTPEnabledByDefaultMigration(t *testing.T) {
	testApp, err := tests.NewTestApp(t.TempDir())
	if err != nil {
		t.Fatal(err)
	}
	defer testApp.Cleanup()

	usersCol, err := testApp.FindCollectionByNameOrId(ColUsers)
	if err != nil {
		t.Fatalf("find users: %v", err)
	}
	if !usersCol.OTP.Enabled {
		t.Errorf("expected users.OTP.Enabled = true by default migration")
	}
	if !usersCol.PasswordAuth.Enabled {
		t.Errorf("expected users.PasswordAuth.Enabled = true by default so both password and OTP modes work locally")
	}

	if err := configureUsersAuthMode(testApp, true, true); err != nil {
		t.Fatalf("configureUsersAuthMode failed: %v", err)
	}
	usersCol, _ = testApp.FindCollectionByNameOrId(ColUsers)
	if !usersCol.OTP.Enabled || usersCol.PasswordAuth.Enabled || usersCol.CreateRule != nil {
		t.Errorf("unexpected otpOnly/disableSignup config: otp=%v password=%v createRule=%v",
			usersCol.OTP.Enabled, usersCol.PasswordAuth.Enabled, usersCol.CreateRule)
	}
}

func TestCookieAuthOTPAndRefreshFlow(t *testing.T) {
	testApp, err := tests.NewTestApp(t.TempDir())
	if err != nil {
		t.Fatal(err)
	}
	defer testApp.Cleanup()

	setupCollections(testApp)
	registerAppHooks(testApp)
	registerAuthHooks(testApp)

	router, err := apis.NewRouter(testApp)
	if err != nil {
		t.Fatalf("new router: %v", err)
	}
	registerAuthRoutesWithConfig(&core.ServeEvent{App: testApp, Router: router}, func() bool { return true }, nil)

	mux, err := router.BuildMux()
	if err != nil {
		t.Fatalf("build mux: %v", err)
	}

	// 1. Unauthenticated /api/auth/me returns authenticated=false
	req := httptest.NewRequest(http.MethodGet, "/api/auth/me", nil)
	rec := httptest.NewRecorder()
	mux.ServeHTTP(rec, req)
	if rec.Code != http.StatusOK {
		t.Fatalf("GET /api/auth/me status = %d, want 200", rec.Code)
	}
	var meResp struct {
		Authenticated bool   `json:"authenticated"`
		Email         string `json:"email"`
		ID            string `json:"id"`
	}
	if err := json.Unmarshal(rec.Body.Bytes(), &meResp); err != nil {
		t.Fatalf("decode /api/auth/me: %v", err)
	}
	if meResp.Authenticated {
		t.Fatalf("expected authenticated=false when unauthenticated")
	}

	// 2. Public auto-create of user with random password (as done by PocketbaseHyttaHubAuth.requestOtp)
	req = httptest.NewRequest(
		http.MethodPost,
		"/api/collections/users/records",
		strings.NewReader(`{"email":"alice@example.com","password":"RandomStrongPassword123!","passwordConfirm":"RandomStrongPassword123!"}`),
	)
	req.Header.Set("Content-Type", "application/json")
	rec = httptest.NewRecorder()
	mux.ServeHTTP(rec, req)
	if rec.Code != http.StatusOK {
		t.Fatalf("POST /api/collections/users/records status = %d, body = %s", rec.Code, rec.Body.String())
	}

	// 3. Create an OTP for alice@example.com and verify via /api/collections/users/auth-with-otp
	user, err := testApp.FindAuthRecordByEmail(ColUsers, "alice@example.com")
	if err != nil {
		t.Fatalf("find user: %v", err)
	}
	otp := core.NewOTP(testApp)
	otp.SetCollectionRef(user.Collection().Id)
	otp.SetRecordRef(user.Id)
	otp.SetSentTo("alice@example.com")
	otp.SetPassword("12345678")
	if err := testApp.Save(otp); err != nil {
		t.Fatalf("save otp: %v", err)
	}

	req = httptest.NewRequest(
		http.MethodPost,
		"/api/collections/users/auth-with-otp",
		strings.NewReader(`{"otpId":"`+otp.Id+`","password":"12345678"}`),
	)
	req.Header.Set("Content-Type", "application/json")
	req.Header.Set("X-Forwarded-Proto", "https")
	rec = httptest.NewRecorder()
	mux.ServeHTTP(rec, req)
	if rec.Code != http.StatusOK {
		t.Fatalf("POST auth-with-otp status = %d, body = %s", rec.Code, rec.Body.String())
	}

	var authCookie *http.Cookie
	for _, c := range rec.Result().Cookies() {
		if c.Name == AuthCookieName {
			authCookie = c
			break
		}
	}
	if authCookie == nil || authCookie.Value == "" {
		t.Fatalf("expected %s cookie to be set on OTP auth", AuthCookieName)
	}
	if !authCookie.HttpOnly || !authCookie.Secure || authCookie.SameSite != http.SameSiteLaxMode || authCookie.Path != "/" {
		t.Errorf("unexpected cookie attributes: HttpOnly=%v Secure=%v SameSite=%v Path=%q",
			authCookie.HttpOnly, authCookie.Secure, authCookie.SameSite, authCookie.Path)
	}

	// 4. Authenticated /api/auth/me via HttpOnly cookie returns authenticated=true
	req = httptest.NewRequest(http.MethodGet, "/api/auth/me", nil)
	req.AddCookie(authCookie)
	rec = httptest.NewRecorder()
	mux.ServeHTTP(rec, req)
	if rec.Code != http.StatusOK {
		t.Fatalf("authenticated /api/auth/me status = %d", rec.Code)
	}
	meResp = struct {
		Authenticated bool   `json:"authenticated"`
		Email         string `json:"email"`
		ID            string `json:"id"`
	}{}
	if err := json.Unmarshal(rec.Body.Bytes(), &meResp); err != nil {
		t.Fatalf("decode authenticated /api/auth/me: %v", err)
	}
	if !meResp.Authenticated || meResp.Email != "alice@example.com" || meResp.ID != user.Id {
		t.Fatalf("unexpected /api/auth/me response: %+v", meResp)
	}

	// 5. POST /api/collections/users/auth-refresh authenticated solely via pb_auth cookie
	//    returns a fresh JWT + record and renews the HttpOnly cookie
	req = httptest.NewRequest(http.MethodPost, "/api/collections/users/auth-refresh", nil)
	req.AddCookie(authCookie)
	rec = httptest.NewRecorder()
	mux.ServeHTTP(rec, req)
	if rec.Code != http.StatusOK {
		t.Fatalf("cookie auth-refresh status = %d, body = %s", rec.Code, rec.Body.String())
	}
	var refreshResp struct {
		Token  string `json:"token"`
		Record struct {
			Email    string `json:"email"`
			Verified bool   `json:"verified"`
		} `json:"record"`
	}
	if err := json.Unmarshal(rec.Body.Bytes(), &refreshResp); err != nil {
		t.Fatalf("decode auth-refresh: %v", err)
	}
	if refreshResp.Token == "" || refreshResp.Record.Email != "alice@example.com" || !refreshResp.Record.Verified {
		t.Fatalf("unexpected auth-refresh response: %+v", refreshResp)
	}
	var refreshedCookie *http.Cookie
	for _, c := range rec.Result().Cookies() {
		if c.Name == AuthCookieName {
			refreshedCookie = c
			break
		}
	}
	if refreshedCookie == nil || refreshedCookie.Value == "" {
		t.Fatalf("expected %s cookie to be refreshed on auth-refresh", AuthCookieName)
	}

	// 6. Cookie-authenticated write to hyttahub_account_events succeeds without Authorization header
	req = httptest.NewRequest(
		http.MethodPost,
		"/api/collections/"+ColAccountEvents+"/records",
		strings.NewReader(`{"app":"template","accountId":"alice@example.com","doc_id":"1","v":1,"t":"@now"}`),
	)
	req.Header.Set("Content-Type", "application/json")
	req.AddCookie(refreshedCookie)
	rec = httptest.NewRecorder()
	mux.ServeHTTP(rec, req)
	if rec.Code != http.StatusOK {
		t.Fatalf("cookie POST hyttahub_account_events status = %d, body = %s", rec.Code, rec.Body.String())
	}

	// 7. Invalid cookie is cleared and /api/auth/me returns authenticated=false
	req = httptest.NewRequest(http.MethodGet, "/api/auth/me", nil)
	req.AddCookie(&http.Cookie{Name: AuthCookieName, Value: "invalid.jwt.token"})
	rec = httptest.NewRecorder()
	mux.ServeHTTP(rec, req)
	if rec.Code != http.StatusOK {
		t.Fatalf("invalid cookie /api/auth/me status = %d", rec.Code)
	}
	meResp.Authenticated = true
	_ = json.Unmarshal(rec.Body.Bytes(), &meResp)
	if meResp.Authenticated {
		t.Fatalf("expected authenticated=false for invalid cookie")
	}
	var clearedCookie *http.Cookie
	for _, c := range rec.Result().Cookies() {
		if c.Name == AuthCookieName {
			clearedCookie = c
			break
		}
	}
	if clearedCookie == nil || clearedCookie.MaxAge >= 0 {
		t.Errorf("expected invalid %s cookie to be cleared, got %+v", AuthCookieName, clearedCookie)
	}

	// 8. POST /api/auth/logout clears the cookie
	req = httptest.NewRequest(http.MethodPost, "/api/auth/logout", nil)
	req.AddCookie(refreshedCookie)
	rec = httptest.NewRecorder()
	mux.ServeHTTP(rec, req)
	if rec.Code != http.StatusOK {
		t.Fatalf("POST /api/auth/logout status = %d", rec.Code)
	}
	clearedCookie = nil
	for _, c := range rec.Result().Cookies() {
		if c.Name == AuthCookieName {
			clearedCookie = c
			break
		}
	}
	if clearedCookie == nil || clearedCookie.MaxAge >= 0 {
		t.Errorf("expected logout to clear %s cookie, got %+v", AuthCookieName, clearedCookie)
	}
}

func TestCredentialedCorsMiddleware(t *testing.T) {
	testApp, err := tests.NewTestApp(t.TempDir())
	if err != nil {
		t.Fatal(err)
	}
	defer testApp.Cleanup()

	router, err := apis.NewRouter(testApp)
	if err != nil {
		t.Fatalf("new router: %v", err)
	}
	registerAuthRoutesWithConfig(
		&core.ServeEvent{App: testApp, Router: router},
		func() bool { return true },
		[]string{"https://app.example.com"},
	)

	mux, err := router.BuildMux()
	if err != nil {
		t.Fatalf("build mux: %v", err)
	}

	// 1. Dev loopback origin gets exact Allow-Origin + Allow-Credentials on OPTIONS and GET
	req := httptest.NewRequest(http.MethodOptions, "/api/auth/me", nil)
	req.Header.Set("Origin", "http://localhost:54321")
	req.Header.Set("Access-Control-Request-Method", "GET")
	rec := httptest.NewRecorder()
	mux.ServeHTTP(rec, req)
	if rec.Code != http.StatusNoContent {
		t.Fatalf("OPTIONS localhost status = %d, want 204", rec.Code)
	}
	if got := rec.Header().Get("Access-Control-Allow-Origin"); got != "http://localhost:54321" {
		t.Errorf("OPTIONS Allow-Origin = %q, want http://localhost:54321", got)
	}
	if got := rec.Header().Get("Access-Control-Allow-Credentials"); got != "true" {
		t.Errorf("OPTIONS Allow-Credentials = %q, want true", got)
	}

	req = httptest.NewRequest(http.MethodGet, "/api/auth/me", nil)
	req.Header.Set("Origin", "http://127.0.0.1:41234")
	rec = httptest.NewRecorder()
	mux.ServeHTTP(rec, req)
	if rec.Code != http.StatusOK {
		t.Fatalf("GET /api/auth/me status = %d, want 200", rec.Code)
	}
	if got := rec.Header().Get("Access-Control-Allow-Origin"); got != "http://127.0.0.1:41234" {
		t.Errorf("GET Allow-Origin = %q, want http://127.0.0.1:41234", got)
	}
	if got := rec.Header().Get("Access-Control-Allow-Credentials"); got != "true" {
		t.Errorf("GET Allow-Credentials = %q, want true", got)
	}

	// 2. Explicitly configured CORS_ORIGINS allowed
	req = httptest.NewRequest(http.MethodGet, "/api/auth/me", nil)
	req.Header.Set("Origin", "https://app.example.com")
	rec = httptest.NewRecorder()
	mux.ServeHTTP(rec, req)
	if got := rec.Header().Get("Access-Control-Allow-Origin"); got != "https://app.example.com" {
		t.Errorf("configured origin Allow-Origin = %q, want https://app.example.com", got)
	}
	if got := rec.Header().Get("Access-Control-Allow-Credentials"); got != "true" {
		t.Errorf("configured origin Allow-Credentials = %q, want true", got)
	}

	// 3. Untrusted and spoofed loopback origins do NOT receive Allow-Credentials
	for _, badOrigin := range []string{"https://evil.example.com", "http://localhost.evil.com"} {
		req = httptest.NewRequest(http.MethodGet, "/api/auth/me", nil)
		req.Header.Set("Origin", badOrigin)
		rec = httptest.NewRecorder()
		mux.ServeHTTP(rec, req)
		if got := rec.Header().Get("Access-Control-Allow-Credentials"); got != "" {
			t.Errorf("origin %q unexpectedly received Allow-Credentials=%q", badOrigin, got)
		}
	}
}
