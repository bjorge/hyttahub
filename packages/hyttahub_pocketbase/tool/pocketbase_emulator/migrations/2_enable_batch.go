package migrations

import (
	"log"

	"ganigeorgiev.com/pocketbase/pocketbase/core"
	m "ganigeorgiev.com/pocketbase/pocketbase/migrations"
)

func init() {
	m.Register(func(app core.App) error {
		settings := app.Settings()
		if !settings.Batch.Enabled {
			settings.Batch.Enabled = true
			if settings.Batch.MaxRequests <= 0 {
				settings.Batch.MaxRequests = 50
			}
			if settings.Batch.Timeout <= 0 {
				settings.Batch.Timeout = 3
			}
			if err := app.Save(settings); err != nil {
				return err
			}
			log.Println("[hyttahub] enabled PocketBase batch API")
		}
		return nil
	}, func(app core.App) error {
		settings := app.Settings()
		if settings.Batch.Enabled {
			settings.Batch.Enabled = false
			return app.Save(settings)
		}
		return nil
	})
}
