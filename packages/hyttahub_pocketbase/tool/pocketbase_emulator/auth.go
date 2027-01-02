package main

import (
	"log"
	"net/http"
	"net/url"
	"os"
	"strings"

	"ganigeorgiev.com/pocketbase/pocketbase/apis"
	"ganigeorgiev.com/pocketbase/pocketbase/core"
	"ganigeorgiev.com/pocketbase/pocketbase/tools/hook"
)

const (
	ColUsers                = "users"
	AuthCookieName          = "pb_auth"
	DefaultAuthCookieMaxAge = 5 * 24 * 60 * 60 // 5 days fallback
)

func isSecureRequest(r *http.Request) bool {
	if r == nil {
		return false
	}
	if r.TLS != nil {
		return true
	}
	if strings.EqualFold(r.Header.Get("X-Forwarded-Proto"), "https") {
		return true
	}
	if strings.Contains(strings.ToLower(r.Header.Get("CF-Visitor")), `"https"`) {
		return true
	}
	return false
}

func authCookieDomain() string {
	return strings.TrimSpace(os.Getenv("AUTH_COOKIE_DOMAIN"))
}

func setAuthCookie(w http.ResponseWriter, r *http.Request, token string, maxAge int) {
	http.SetCookie(w, &http.Cookie{
		Name:     AuthCookieName,
		Value:    token,
		Path:     "/",
		Domain:   authCookieDomain(),
		MaxAge:   maxAge,
		HttpOnly: true,
		SameSite: http.SameSiteLaxMode,
		Secure:   isSecureRequest(r),
	})
}

func clearAuthCookie(w http.ResponseWriter, r *http.Request) {
	http.SetCookie(w, &http.Cookie{
		Name:     AuthCookieName,
		Value:    "",
		Path:     "/",
		Domain:   authCookieDomain(),
		MaxAge:   -1,
		HttpOnly: true,
		SameSite: http.SameSiteLaxMode,
		Secure:   isSecureRequest(r),
	})
}

func parseOriginsList(raw string) []string {
	parts := strings.FieldsFunc(raw, func(r rune) bool {
		return r == ',' || r == ';' || r == '\n' || r == '\r' || r == ' '
	})
	seen := make(map[string]struct{}, len(parts))
	origins := make([]string, 0, len(parts))
	for _, part := range parts {
		origin := strings.TrimRight(strings.TrimSpace(part), "/")
		if origin == "" {
			continue
		}
		key := strings.ToLower(origin)
		if _, exists := seen[key]; exists {
			continue
		}
		seen[key] = struct{}{}
		origins = append(origins, origin)
	}
	return origins
}

func isLoopbackOrigin(origin string) bool {
	u, err := url.Parse(origin)
	if err != nil {
		return false
	}
	if u.Scheme != "http" && u.Scheme != "https" {
		return false
	}
	host := strings.ToLower(u.Hostname())
	return host == "localhost" || host == "127.0.0.1" || host == "::1"
}

func isAllowedCredentialedOrigin(origin string, isDev bool, allowedOrigins []string) bool {
	origin = strings.TrimRight(strings.TrimSpace(origin), "/")
	if origin == "" {
		return false
	}
	for _, allowed := range allowedOrigins {
		if strings.EqualFold(origin, allowed) {
			return true
		}
	}
	return isDev && isLoopbackOrigin(origin)
}

func configureUsersAuthMode(app core.App, otpOnly bool, disableSignup bool) error {
	if !otpOnly && !disableSignup {
		return nil
	}

	col, err := app.FindCollectionByNameOrId(ColUsers)
	if err != nil {
		return err
	}

	changed := false
	if otpOnly {
		if !col.OTP.Enabled {
			col.OTP.Enabled = true
			changed = true
		}
		if col.PasswordAuth.Enabled {
			col.PasswordAuth.Enabled = false
			changed = true
		}
	}
	if disableSignup && col.CreateRule != nil {
		col.CreateRule = nil
		changed = true
	}

	if changed {
		if err := app.Save(col); err != nil {
			return err
		}
		log.Printf("[hyttahub] updated users auth config: otp=%v password=%v publicSignup=%v",
			col.OTP.Enabled, col.PasswordAuth.Enabled, col.CreateRule != nil)
	}
	return nil
}

func registerAuthHooks(app core.App) {
	// Store the issued PocketBase auth token in an HttpOnly cookie whenever a user authenticates
	// (OTP login, password login, or token refresh).
	app.OnRecordAuthRequest(ColUsers).BindFunc(func(e *core.RecordAuthRequestEvent) error {
		maxAge := int(e.Record.Collection().AuthToken.Duration)
		if maxAge <= 0 {
			maxAge = DefaultAuthCookieMaxAge
		}
		setAuthCookie(e.Response, e.Request, e.Token, maxAge)
		return e.Next()
	})

	// Clear the auth cookie when a user deletes their own auth record.
	app.OnRecordDeleteRequest(ColUsers).BindFunc(func(e *core.RecordRequestEvent) error {
		isSelf := e.Auth != nil && e.Record != nil && e.Auth.Id == e.Record.Id
		if err := e.Next(); err != nil {
			return err
		}
		if isSelf {
			clearAuthCookie(e.Response, e.Request)
		}
		return nil
	})
}

func registerAuthRoutes(se *core.ServeEvent) {
	registerAuthRoutesWithConfig(se, se.App.IsDev, parseOriginsList(corsOrigins))
}

func registerAuthRoutesWithConfig(se *core.ServeEvent, isDev func() bool, allowedOrigins []string) {
	// Handle preflight OPTIONS for credentialed CORS origins before PocketBase's default CORS middleware.
	se.Router.Bind(&hook.Handler[*core.RequestEvent]{
		Id:       "hyttahubCredentialedCorsPreflight",
		Priority: apis.DefaultCorsMiddlewarePriority - 1,
		Func: func(e *core.RequestEvent) error {
			origin := e.Request.Header.Get("Origin")
			if e.Request.Method == http.MethodOptions && isAllowedCredentialedOrigin(origin, isDev(), allowedOrigins) {
				h := e.Response.Header()
				h.Set("Access-Control-Allow-Origin", origin)
				h.Set("Access-Control-Allow-Credentials", "true")
				h.Add("Vary", "Origin")
				h.Set("Access-Control-Allow-Methods", "GET, HEAD, PUT, PATCH, POST, DELETE")
				reqHeaders := e.Request.Header.Get("Access-Control-Request-Headers")
				if reqHeaders != "" {
					h.Set("Access-Control-Allow-Headers", reqHeaders)
				} else {
					h.Set("Access-Control-Allow-Headers", "Authorization, Content-Type, Accept, Accept-Language, X-Auth-Email")
				}
				h.Set("Access-Control-Max-Age", "86400")
				return e.NoContent(http.StatusNoContent)
			}
			return e.Next()
		},
	})

	// Override Access-Control-Allow-Origin with the exact origin + Allow-Credentials: true for allowed
	// credentialed origins after PocketBase's default wildcard CORS middleware runs.
	se.Router.Bind(&hook.Handler[*core.RequestEvent]{
		Id:       "hyttahubCredentialedCors",
		Priority: apis.DefaultCorsMiddlewarePriority + 1,
		Func: func(e *core.RequestEvent) error {
			origin := e.Request.Header.Get("Origin")
			if isAllowedCredentialedOrigin(origin, isDev(), allowedOrigins) {
				h := e.Response.Header()
				h.Set("Access-Control-Allow-Origin", origin)
				h.Set("Access-Control-Allow-Credentials", "true")
				h.Add("Vary", "Origin")
			}
			return e.Next()
		},
	})

	// Load authenticated record from the HttpOnly pb_auth cookie after PocketBase's LoadAuthToken middleware.
	// Explicit Authorization headers (such as PocketBase Admin UI /_/ requests) always take precedence.
	// Also populate the Authorization header when loading from the cookie so PocketBase's built-in
	// /api/collections/users/auth-refresh endpoint issues a fresh JWT and slides the cookie expiration.
	// If the cookie token is invalid or expired, clear it and leave e.Auth = nil so login/me endpoints still work.
	se.Router.Bind(&hook.Handler[*core.RequestEvent]{
		Id:       "hyttahubCookieAuth",
		Priority: apis.DefaultLoadAuthTokenMiddlewarePriority + 1,
		Func: func(e *core.RequestEvent) error {
			path := e.Request.URL.Path
			if e.Auth == nil && strings.HasPrefix(path, "/api/") {
				if c, err := e.Request.Cookie(AuthCookieName); err == nil && c.Value != "" {
					if rec, err := e.App.FindAuthRecordByToken(c.Value, core.TokenTypeAuth); err == nil && rec != nil {
						e.Auth = rec
						if e.Request.Header.Get("Authorization") == "" {
							e.Request.Header.Set("Authorization", c.Value)
						}
					} else {
						clearAuthCookie(e.Response, e.Request)
					}
				}
			}
			return e.Next()
		},
	})

	// Check whether the current request has a valid authenticated users session.
	se.Router.GET("/api/auth/me", func(e *core.RequestEvent) error {
		e.Response.Header().Set("Cache-Control", "no-store")

		if e.Auth == nil || e.Auth.Collection().Name != ColUsers {
			return e.JSON(http.StatusOK, map[string]any{
				"authenticated": false,
			})
		}

		return e.JSON(http.StatusOK, map[string]any{
			"authenticated": true,
			"id":            e.Auth.Id,
			"email":         e.Auth.Email(),
		})
	})

	// Clear the HttpOnly auth cookie to log out.
	se.Router.POST("/api/auth/logout", func(e *core.RequestEvent) error {
		e.Response.Header().Set("Cache-Control", "no-store")
		clearAuthCookie(e.Response, e.Request)
		return e.JSON(http.StatusOK, map[string]any{
			"ok": true,
		})
	})
}
