package main

import (
	"fmt"
	"log"
	"os"
	"strconv"
	"strings"

	"ganigeorgiev.com/pocketbase/pocketbase/core"
)

const (
	DefaultAppName  = "HyttaHub"
	DefaultSMTPPort = 587
)

func configureMailerFromEnv(app core.App) error {
	return configureMailer(app, app.IsDev())
}

func configureMailer(app core.App, isDev bool) error {
	settings := app.Settings()
	changed := false

	if settings.Meta.AppName == "" || settings.Meta.AppName == "Acme" {
		settings.Meta.AppName = DefaultAppName
		changed = true
	}

	host := strings.TrimSpace(os.Getenv("SMTP_HOST"))
	if host != "" {
		port := DefaultSMTPPort
		if rawPort := strings.TrimSpace(os.Getenv("SMTP_PORT")); rawPort != "" {
			parsedPort, err := strconv.Atoi(rawPort)
			if err != nil || parsedPort <= 0 {
				return fmt.Errorf("invalid SMTP_PORT %q", rawPort)
			}
			port = parsedPort
		}

		tls := port == 465
		if rawTLS := strings.TrimSpace(os.Getenv("SMTP_TLS")); rawTLS != "" {
			parsedTLS, err := strconv.ParseBool(rawTLS)
			if err != nil {
				return fmt.Errorf("invalid SMTP_TLS %q: %w", rawTLS, err)
			}
			tls = parsedTLS
		}

		settings.SMTP.Enabled = true
		settings.SMTP.Host = host
		settings.SMTP.Port = port
		settings.SMTP.Username = os.Getenv("SMTP_USERNAME")
		settings.SMTP.Password = os.Getenv("SMTP_PASSWORD")
		settings.SMTP.TLS = tls
		settings.SMTP.AuthMethod = strings.TrimSpace(os.Getenv("SMTP_AUTH_METHOD"))

		if senderAddr := strings.TrimSpace(os.Getenv("SMTP_SENDER_ADDRESS")); senderAddr != "" {
			settings.Meta.SenderAddress = senderAddr
		}
		if senderName := strings.TrimSpace(os.Getenv("SMTP_SENDER_NAME")); senderName != "" {
			settings.Meta.SenderName = senderName
		} else if settings.Meta.SenderName == "" || settings.Meta.SenderName == "Support" {
			settings.Meta.SenderName = DefaultAppName
		}

		if err := app.Save(settings); err != nil {
			return fmt.Errorf("save SMTP settings: %w", err)
		}

		log.Printf("[hyttahub] SMTP mail enabled from env: host=%s port=%d tls=%v sender=%s",
			settings.SMTP.Host, settings.SMTP.Port, settings.SMTP.TLS, settings.Meta.SenderAddress)
		return nil
	}

	// No SMTP_HOST passed in:
	// - In dev mode (--dev), disable SMTP so OnMailerSend logs emails to console instead of failing via sendmail.
	// - In production (non-dev), preserve any manually configured Admin UI SMTP settings.
	if isDev {
		if settings.SMTP.Enabled {
			settings.SMTP.Enabled = false
			changed = true
		}
		if changed {
			if err := app.Save(settings); err != nil {
				return fmt.Errorf("save dev mail settings: %w", err)
			}
		}
		log.Println("[hyttahub] SMTP_HOST not set in dev mode: OTP and other emails will be logged to console instead of sent")
		return nil
	}

	if changed {
		if err := app.Save(settings); err != nil {
			return fmt.Errorf("save mail meta settings: %w", err)
		}
	}
	return nil
}

func registerDevMailerHook(app core.App) {
	registerDevMailerHookWithCheck(app, app.IsDev, nil)
}

func registerDevMailerHookWithCheck(app core.App, isDev func() bool, onIntercept func(e *core.MailerEvent)) {
	app.OnMailerSend().BindFunc(func(e *core.MailerEvent) error {
		if isDev() && !e.App.Settings().SMTP.Enabled {
			to := make([]string, 0, len(e.Message.To))
			for _, addr := range e.Message.To {
				to = append(to, addr.Address)
			}
			log.Printf("[hyttahub] [DEV MAIL] to=%s subject=%q\n%s",
				strings.Join(to, ", "),
				e.Message.Subject,
				strings.TrimSpace(e.Message.HTML),
			)
			if onIntercept != nil {
				onIntercept(e)
			}
			return nil
		}
		return e.Next()
	})
}
