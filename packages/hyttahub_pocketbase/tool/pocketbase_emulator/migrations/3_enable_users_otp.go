package migrations

import (
	"log"

	"ganigeorgiev.com/pocketbase/pocketbase/core"
	m "ganigeorgiev.com/pocketbase/pocketbase/migrations"
)

func init() {
	m.Register(func(app core.App) error {
		col, err := app.FindCollectionByNameOrId("users")
		if err != nil {
			return err
		}

		if !col.OTP.Enabled {
			col.OTP.Enabled = true
			if err := app.Save(col); err != nil {
				return err
			}
			log.Println("[hyttahub] enabled OTP auth on users collection")
		}
		return nil
	}, func(app core.App) error {
		col, err := app.FindCollectionByNameOrId("users")
		if err != nil {
			return err
		}

		if col.OTP.Enabled {
			col.OTP.Enabled = false
			return app.Save(col)
		}
		return nil
	})
}
