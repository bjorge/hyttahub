package main

import (
	"crypto/sha1"
	"encoding/base64"
	"encoding/hex"
	"encoding/json"
	"fmt"
	"log"
	"os"
	"strings"
	"sync"
	"time"

	"io"
	"path/filepath"

	"ganigeorgiev.com/pocketbase/dbx"
	"ganigeorgiev.com/pocketbase/pocketbase"
	"ganigeorgiev.com/pocketbase/pocketbase/apis"
	"ganigeorgiev.com/pocketbase/pocketbase/core"
	"ganigeorgiev.com/pocketbase/pocketbase/plugins/migratecmd"
	"ganigeorgiev.com/pocketbase/pocketbase/tools/hook"
	"github.com/google/uuid"
	"google.golang.org/protobuf/proto"

	_ "pocketbase_emulator/migrations"
	"pocketbase_emulator/models"
)

var allowSelfJoin = false
var allowAnonymous = false
var otpOnly = false
var disableSignup = false
var corsOrigins = ""
var rulesFilePath = ""
var seedApps []string
var seedUser = ""

func parseSeedAppsEnv(val string) []string {
	if strings.TrimSpace(val) == "" {
		return nil
	}
	return normalizeSeedApps(strings.Split(val, ","))
}

func normalizeSeedApps(raw []string) []string {
	seen := make(map[string]struct{}, len(raw))
	var result []string
	for _, entry := range raw {
		for _, part := range strings.Split(entry, ",") {
			appId := strings.TrimSpace(part)
			if appId == "" {
				continue
			}
			if _, exists := seen[appId]; exists {
				continue
			}
			seen[appId] = struct{}{}
			result = append(result, appId)
		}
	}
	return result
}

type CollectionRules map[string]struct {
	ListRule   *string `json:"listRule"`
	ViewRule   *string `json:"viewRule"`
	CreateRule *string `json:"createRule"`
	UpdateRule *string `json:"updateRule"`
	DeleteRule *string `json:"deleteRule"`
}

func loadCollectionRules() CollectionRules {
	targetPath := rulesFilePath
	if targetPath == "" {
		if allowSelfJoin {
			if _, err := os.Stat("rules.self_join.json"); err == nil {
				targetPath = "rules.self_join.json"
			}
		}
		if targetPath == "" && allowAnonymous {
			if _, err := os.Stat("rules.anonymous.json"); err == nil {
				targetPath = "rules.anonymous.json"
			}
		}
		if targetPath == "" {
			targetPath = "rules.json"
		}
	}

	data, err := os.ReadFile(targetPath)
	if err != nil {
		log.Printf("[hyttahub] Notice: rules file (%s) not read (%v), using default rules", targetPath, err)
		return nil
	}

	var rules CollectionRules
	if err := json.Unmarshal(data, &rules); err != nil {
		log.Printf("[hyttahub] Warning: failed to parse rules file %s: %v", targetPath, err)
		return nil
	}

	log.Printf("[hyttahub] Loaded collection rules from file: %s", targetPath)
	return rules
}

func generateId() string {
	const validChars = "123456789ABCDE"
	const allValidChars = "123456789ABCDEFG"

	seed := uint64(time.Now().UnixNano())
	firstChar := validChars[int(seed%uint64(len(validChars)))]

	remainingChars := make([]byte, 7)
	for i := 0; i < 7; i++ {
		seed = seed*1103515245 + 12345
		remainingChars[i] = allValidChars[int((seed>>16)%uint64(len(allValidChars)))]
	}

	return string(firstChar) + string(remainingChars)
}

func copyFileLocal(src, dst string) error {
	in, err := os.Open(src)
	if err != nil {
		return err
	}
	defer in.Close()
	out, err := os.Create(dst)
	if err != nil {
		return err
	}
	defer out.Close()
	_, err = io.Copy(out, in)
	return err
}

func main() {
	app := pocketbase.New()

	app.RootCmd.PersistentFlags().BoolVar(
		&allowSelfJoin,
		"allow-self-join",
		os.Getenv("ALLOW_SELF_JOIN") == "1" || os.Getenv("ALLOW_SELF_JOIN") == "true",
		"Allow authenticated users to self-join sites",
	)
	app.RootCmd.PersistentFlags().BoolVar(
		&allowAnonymous,
		"allow-anonymous",
		os.Getenv("ALLOW_ANONYMOUS") == "1" || os.Getenv("ALLOW_ANONYMOUS") == "true",
		"Allow anonymous users via X-Auth-Email header",
	)
	app.RootCmd.PersistentFlags().StringVar(
		&rulesFilePath,
		"rules-file",
		os.Getenv("RULES_FILE"),
		"Path to custom JSON collection rules file (defaults to rules.json)",
	)

	app.RootCmd.PersistentFlags().StringSliceVar(
		&seedApps,
		"seed-apps",
		parseSeedAppsEnv(os.Getenv("SEED_APPS")),
		"Comma-separated list of app IDs to seed with initial service data (or set SEED_APPS env var)",
	)
	app.RootCmd.PersistentFlags().StringVar(
		&seedUser,
		"seed-user",
		os.Getenv("SEED_USER"),
		"Email of the initial service admin user to seed (or set SEED_USER env var)",
	)
	app.RootCmd.PersistentFlags().BoolVar(
		&otpOnly,
		"otp-only",
		os.Getenv("OTP_ONLY") == "1" || os.Getenv("OTP_ONLY") == "true",
		"Disable password auth on users collection and enforce OTP-only login (or set OTP_ONLY env var)",
	)
	app.RootCmd.PersistentFlags().BoolVar(
		&disableSignup,
		"disable-signup",
		os.Getenv("DISABLE_SIGNUP") == "1" || os.Getenv("DISABLE_SIGNUP") == "true",
		"Disable public account creation on users collection (or set DISABLE_SIGNUP env var)",
	)
	app.RootCmd.PersistentFlags().StringVar(
		&corsOrigins,
		"cors-origins",
		os.Getenv("CORS_ORIGINS"),
		"Comma-separated origins allowed for credentialed CORS requests (or set CORS_ORIGINS env var)",
	)

	log.Printf("[hyttahub] Starting PocketBase Emulator (Flat Schema)...")

	migratecmd.MustRegister(app, app.RootCmd, migratecmd.Config{
		Automigrate: true,
	})

	registerAppHooks(app)
	registerAuthHooks(app)
	registerDevMailerHook(app)

	app.OnServe().Bind(&hook.Handler[*core.ServeEvent]{
		Func: func(se *core.ServeEvent) error {
			if err := configureMailerFromEnv(se.App); err != nil {
				log.Printf("[hyttahub] Warning: mailer configuration error: %v", err)
			}
			if err := configureUsersAuthMode(se.App, otpOnly, disableSignup); err != nil {
				log.Printf("[hyttahub] Warning: failed to configure users auth mode: %v", err)
			}
			registerAuthRoutes(se)
			if err := seedInitialServiceData(app, seedApps, seedUser); err != nil {
				log.Printf("[hyttahub] Warning: failed to seed initial service data: %v", err)
			}
			return se.Next()
		},
		Priority: 99999,
	})

	if err := app.Start(); err != nil {
		log.Fatal(err)
	}
}

var migrateMutex sync.Mutex

// migrate creates the 7 flat collections if they don't exist
func migrate(app core.App) error {
	migrateMutex.Lock()
	defer migrateMutex.Unlock()

	loadedRules := loadCollectionRules()

	collections := []struct {
		Name    string
		IdField string
		IsEvent bool
		IsUser  bool
		IsFile  bool
	}{
		{Name: ColSiteUsers, IdField: FieldSiteId, IsUser: true},
		{Name: ColServiceUsers, IdField: FieldServiceId, IsUser: true},
		{Name: ColBetaUsers, IdField: FieldServiceId, IsUser: true},
		{Name: ColSiteEvents, IdField: FieldSiteId, IsEvent: true},
		{Name: ColSiteFiles, IdField: FieldSiteId, IsFile: true},
		{Name: ColAccountEvents, IdField: FieldAccountId, IsEvent: true},
		{Name: ColServiceEvents, IdField: FieldServiceId, IsEvent: true},
	}

	for _, cfg := range collections {
		col, _ := app.FindCollectionByNameOrId(cfg.Name)
		isNew := col == nil
		if isNew {
			col = core.NewBaseCollection(cfg.Name)
		}

		if rules, found := loadedRules[cfg.Name]; found {
			col.ListRule = rules.ListRule
			col.ViewRule = rules.ViewRule
			col.CreateRule = rules.CreateRule
			col.UpdateRule = rules.UpdateRule
			col.DeleteRule = rules.DeleteRule
		} else {
			log.Printf("[hyttahub] Warning: No rules configuration found for collection %s", cfg.Name)
		}

		if isNew {
			// Core fields
			col.Fields.Add(&core.TextField{Name: FieldApp, Required: true})
			col.Fields.Add(&core.TextField{Name: cfg.IdField, Required: true})
			col.Fields.Add(&core.TextField{Name: FieldDocId, Required: true})

			// Indexes
			if cfg.IsEvent {
				col.Fields.Add(&core.NumberField{Name: FieldVersion})
				col.Fields.Add(&core.TextField{Name: FieldPayload})
				col.Fields.Add(&core.DateField{Name: FieldTimeStamp})
				col.Indexes = append(col.Indexes, fmt.Sprintf("CREATE UNIQUE INDEX idx_%s_app_%s_v ON %s (%s, %s, %s)", cfg.Name, cfg.IdField, cfg.Name, FieldApp, cfg.IdField, FieldVersion))
			} else if cfg.IsUser {
				col.Fields.Add(&core.NumberField{Name: FieldUserId})
				col.Fields.Add(&core.DateField{Name: FieldTimeStamp})
				col.Fields.Add(&core.TextField{Name: FieldMarkDelete})
				col.Fields.Add(&core.TextField{Name: FieldMarkCopy})
				if cfg.Name == ColBetaUsers {
					col.Fields.Add(&core.TextField{Name: FieldBetaUsers})
				}
				col.Indexes = append(col.Indexes, fmt.Sprintf("CREATE UNIQUE INDEX idx_%s_app_%s_doc_id ON %s (%s, %s, %s)", cfg.Name, cfg.IdField, cfg.Name, FieldApp, cfg.IdField, FieldDocId))
			} else if cfg.IsFile {
				col.Fields.Add(&core.FileField{Name: FieldFile, MaxSelect: 1, MaxSize: 10 * 1024 * 1024})
				col.Indexes = append(col.Indexes, fmt.Sprintf("CREATE UNIQUE INDEX idx_%s_app_%s_doc_id ON %s (%s, %s, %s)", cfg.Name, cfg.IdField, cfg.Name, FieldApp, cfg.IdField, FieldDocId))
			}
		}

		if err := app.Save(col); err != nil {
			log.Printf("[hyttahub] ERROR saving %s: %v", cfg.Name, err)
			return err
		}
	}
	return nil
}

func seedInitialServiceData(app core.App, appIds []string, adminEmail string) error {
	const serviceId = "status"

	normalizedApps := normalizeSeedApps(appIds)
	if len(normalizedApps) == 0 {
		log.Printf("[hyttahub] No seed apps configured (set --seed-apps or SEED_APPS); skipping initial service data seeding")
		return nil
	}

	adminEmail = strings.TrimSpace(adminEmail)
	if adminEmail == "" {
		log.Printf("[hyttahub] No seed user configured (set --seed-user or SEED_USER); skipping initial service data seeding")
		return nil
	}

	// 1. Ensure user exists in "users" auth collection
	usersCol, err := app.FindCollectionByNameOrId("users")
	if err == nil && usersCol != nil {
		user, _ := app.FindAuthRecordByEmail("users", adminEmail)
		if user == nil {
			newUser := core.NewRecord(usersCol)
			newUser.SetEmail(adminEmail)
			newUser.SetPassword("Admin1234!")
			newUser.SetVerified(true)
			if err := app.Save(newUser); err != nil {
				log.Printf("[hyttahub] Warning: failed to seed user %s: %v", adminEmail, err)
			} else {
				log.Printf("[hyttahub] Seeded initial user: %s", adminEmail)
			}
		}
	}

	serviceUsersCol, err := app.FindCollectionByNameOrId(ColServiceUsers)
	if err != nil {
		return fmt.Errorf("service users collection not found: %w", err)
	}

	serviceEventsCol, err := app.FindCollectionByNameOrId(ColServiceEvents)
	if err != nil {
		return fmt.Errorf("service events collection not found: %w", err)
	}

	for _, appId := range normalizedApps {
		// 2. Ensure initial service user exists in hyttahub_service_users
		existingServiceUsers, err := app.FindRecordsByFilter(
			ColServiceUsers,
			"app = {:app} && serviceId = {:serviceId} && doc_id = {:doc_id}",
			"",
			1,
			0,
			dbx.Params{
				"app":       appId,
				"serviceId": serviceId,
				"doc_id":    adminEmail,
			},
		)
		if err == nil && len(existingServiceUsers) == 0 {
			rec := core.NewRecord(serviceUsersCol)
			rec.Set(FieldApp, appId)
			rec.Set(FieldServiceId, serviceId)
			rec.Set(FieldDocId, adminEmail)
			rec.Set(FieldUserId, 1)
			rec.Set(FieldTimeStamp, time.Now().UTC().Format("2006-01-02 15:04:05.000Z"))
			if err := app.Save(rec); err != nil {
				log.Printf("[hyttahub] Error seeding service user %s for %s: %v", adminEmail, appId, err)
				return err
			}
			log.Printf("[hyttahub] Seeded initial service user: %s for %s/%s", adminEmail, appId, serviceId)
		}

		// 3. Ensure initial service event (v1) exists in hyttahub_service_events
		existingEvents, err := app.FindRecordsByFilter(
			ColServiceEvents,
			"app = {:app} && serviceId = {:serviceId} && doc_id = {:doc_id}",
			"",
			1,
			0,
			dbx.Params{
				"app":       appId,
				"serviceId": serviceId,
				"doc_id":    "1",
			},
		)
		if err == nil && len(existingEvents) == 0 {
			initialEvent := &models.ServiceEvent{
				Version: 1,
				Author:  1,
				EventType: &models.ServiceEvent_InitialEvent_{
					InitialEvent: &models.ServiceEvent_InitialEvent{
						Instance: uuid.NewString(),
						Alias:    "Admin",
						Filter:   &models.BloomFilter{},
						AppName:  appId,
						AppId:    appId,
					},
				},
			}

			eBytes, err := proto.Marshal(initialEvent)
			if err != nil {
				return fmt.Errorf("failed to marshal initial service event for %s: %w", appId, err)
			}
			encoded := base64.StdEncoding.EncodeToString(eBytes)

			eventRec := core.NewRecord(serviceEventsCol)
			eventRec.Set(FieldApp, appId)
			eventRec.Set(FieldServiceId, serviceId)
			eventRec.Set(FieldDocId, "1")
			eventRec.Set(FieldVersion, 1)
			eventRec.Set(FieldPayload, encoded)
			eventRec.Set(FieldTimeStamp, time.Now().UTC().Format("2006-01-02 15:04:05.000Z"))
			if err := app.Save(eventRec); err != nil {
				log.Printf("[hyttahub] Error seeding initial service event for %s: %v", appId, err)
				return err
			}
			log.Printf("[hyttahub] Seeded initial service event v1 for %s/%s", appId, serviceId)
		}
	}

	return nil
}

// appendEventAttempts bounds the retries when a server-side event's version
// is taken by a concurrent client write.
const appendEventAttempts = 5

// beforeAppendInsert, if set, runs between reading the latest version and
// inserting a server-side event. Tests use it to simulate a client write
// winning the race for that version.
var beforeAppendInsert func(colName string, idValue string, version int, attempt int)

func registerAppHooks(app core.App) {

	app.OnServe().Bind(&hook.Handler[*core.ServeEvent]{
		Func: func(se *core.ServeEvent) error {
			// Run migration to ensure the 7 flat collections exist
			if err := migrate(app); err != nil {
				log.Fatalf("[hyttahub] Migration failed: %v", err)
			}

			se.Router.GET("/{path...}", apis.Static(os.DirFS(app.DataDir()+"/../pb_public"), false))
			
			// Anonymous Auth Middleware
			se.Router.Bind(&hook.Handler[*core.RequestEvent]{
				Func: func(e *core.RequestEvent) error {
					reqPath := e.Request.URL.Path
					reqMethod := e.Request.Method

					if allowAnonymous && e.Auth == nil {
						if authEmail := e.Request.Header.Get("X-Auth-Email"); authEmail != "" {
							user, _ := app.FindAuthRecordByEmail("users", authEmail)
							if user == nil {
								usersCol, _ := app.FindCollectionByNameOrId("users")
								if usersCol != nil {
									user = core.NewRecord(usersCol)
									user.Set("email", authEmail)
									user.SetVerified(true)
									h := sha1.Sum([]byte(authEmail))
									user.Id = hex.EncodeToString(h[:])[:15]
									log.Printf("[hyttahub] Header Auth: Virtual user for %s (id: %s) -> %s %s", authEmail, user.Id, reqMethod, reqPath)
								}
							} else {
								log.Printf("[hyttahub] Header Auth: Existing user for %s (id: %s) -> %s %s", authEmail, user.Id, reqMethod, reqPath)
							}
							if user != nil {
								e.Auth = user
							}
						}
					}
					return e.Next()
				},
				Priority: -99999,
			})
			return se.Next()
		},
	})

	// Security logic for Creates
	app.OnRecordCreateRequest().Bind(&hook.Handler[*core.RecordRequestEvent]{
		Func: func(e *core.RecordRequestEvent) error {
			colName := e.Record.Collection().Name

			if e.HasSuperuserAuth() {
				return e.Next()
			}

			if e.Record.GetString(FieldTimeStamp) == "" || e.Record.GetString(FieldTimeStamp) == "@now" {
				e.Record.Set(FieldTimeStamp, time.Now().UTC().Format("2006-01-02 15:04:05.000Z"))
			}

			appId := e.Record.GetString(FieldApp)
			if appId == "" {
				// Not a hyttahub flat collection record if it has no app
				return e.Next()
			}

			// Helper to get authEmail, returning error if not authenticated
			getAuthEmail := func() (string, error) {
				authEmail := ""
				if e.Auth != nil {
					authEmail = e.Auth.GetString("email")
				}
				if authEmail == "" {
					return "", apis.NewUnauthorizedError("Unauthorized", nil)
				}
				return authEmail, nil
			}

			if colName == ColSiteUsers || colName == ColServiceUsers || colName == ColBetaUsers {
				siteIdField := FieldSiteId
				if colName == ColServiceUsers || colName == ColBetaUsers {
					siteIdField = FieldServiceId
				}
				siteId := e.Record.GetString(siteIdField)

				count, _ := app.CountRecords(colName, dbx.NewExp("app = {:app} AND "+siteIdField+" = {:siteId}", dbx.Params{"app": appId, "siteId": siteId}))
				if count == 0 {
					return e.Next() // First user/document allowed
				}

				authEmail, err := getAuthEmail()
				if err != nil {
					return err
				}

				memberCol := colName
				if colName == ColBetaUsers {
					memberCol = ColServiceUsers
				}

				records, err := app.FindRecordsByFilter(memberCol, "app = {:app} && "+siteIdField+" = {:siteId} && doc_id = {:email}", "", 1, 0, dbx.Params{"app": appId, "siteId": siteId, "email": authEmail})
				if err != nil || len(records) == 0 {
					log.Printf("[DEBUG] Failed to find existing member. app=%s, siteId=%s, authEmail=%s, err=%v, len(records)=%d", appId, siteId, authEmail, err, len(records))
					if allowSelfJoin && colName == ColSiteUsers && e.Record.GetString(FieldDocId) == authEmail {
						return e.Next()
					}
					return apis.NewForbiddenError("Only existing members can add users.", nil)
				}
				return e.Next()
			}

			if colName == ColServiceEvents {
				serviceId := e.Record.GetString(FieldServiceId)
				count, _ := app.CountRecords(colName, dbx.NewExp("app = {:app} AND serviceId = {:serviceId}", dbx.Params{"app": appId, "serviceId": serviceId}))
				if count == 0 {
					return e.Next() // First event allowed
				}

				authEmail, err := getAuthEmail()
				if err != nil {
					return err
				}

				records, err := app.FindRecordsByFilter(ColServiceUsers, "app = {:app} && serviceId = {:serviceId} && doc_id = {:email}", "", 1, 0, dbx.Params{"app": appId, "serviceId": serviceId, "email": authEmail})
				if err != nil || len(records) == 0 {
					return apis.NewForbiddenError("Only service members can create events", nil)
				}
				return e.Next()
			}

			if colName == ColSiteFiles {
				authEmail, err := getAuthEmail()
				if err != nil {
					return err
				}

				siteId := e.Record.GetString(FieldSiteId)
				records, err := app.FindRecordsByFilter(ColSiteUsers, "app = {:app} && siteId = {:siteId} && doc_id = {:email}", "", 1, 0, dbx.Params{"app": appId, "siteId": siteId, "email": authEmail})
				if err != nil || len(records) == 0 {
					return apis.NewForbiddenError("Only site members can upload files", nil)
				}
				return e.Next()
			}

			if colName == ColAccountEvents {
				authEmail, err := getAuthEmail()
				if err != nil {
					return err
				}

				accountId := e.Record.GetString(FieldAccountId)
				if authEmail != accountId {
					return apis.NewForbiddenError("You can only create events for your own account", nil)
				}
				return e.Next()
			}

			return e.Next()
		},
		Priority: -99999,
	})

	// User deletion cascade
	app.OnRecordAfterDeleteSuccess().BindFunc(func(e *core.RecordEvent) error {
		if e.Record.Collection().Name == "users" {
			email := e.Record.GetString("email")
			if email != "" {
				log.Printf("[hyttahub] Auth user deleted (%s). Cleaning up account collections...", email)
				// Delete all account events for this email
				events, _ := app.FindRecordsByFilter(ColAccountEvents, "accountId = {:email}", "", 0, 0, dbx.Params{"email": email})
				for _, ev := range events {
					app.Delete(ev)
				}
			}
		}
		return e.Next()
	})

	app.OnRecordAfterUpdateSuccess().BindFunc(func(e *core.RecordEvent) error {
		colName := e.Record.Collection().Name
		if colName != ColSiteUsers {
			return e.Next()
		}

		mValue := e.Record.GetString(FieldMarkDelete)
		copyValue := e.Record.GetString(FieldMarkCopy)
		if mValue == "" && copyValue == "" {
			return e.Next()
		}

		appId := e.Record.GetString(FieldApp)
		siteId := e.Record.GetString(FieldSiteId)
		email := e.Record.GetString(FieldDocId)

		saveGenericEvent := func(targetColName string, idField string, idValue string, version int, base64Payload string, eventType string) error {
			col, _ := app.FindCollectionByNameOrId(targetColName)
			if col != nil {
				record := core.NewRecord(col)
				record.Set(FieldApp, appId)
				record.Set(idField, idValue)
				record.Set(FieldDocId, fmt.Sprintf("%d", version))
				record.Set(FieldVersion, version)
				record.Set(FieldPayload, base64Payload)
				record.Set(FieldTimeStamp, time.Now().UTC().Format("2006-01-02 15:04:05.000Z"))
				if err := app.Save(record); err != nil {
					log.Printf("[hyttahub] ERROR saving %s: %v", targetColName, err)
					return err
				}
				return nil
			}
			return fmt.Errorf("collection %s not found", targetColName)
		}

		// appendEvent writes an event at latest+1. Clients write to the same
		// collections concurrently, so the version read here may be taken by
		// the time we insert (the unique (app, id, v) index rejects it). Re-read
		// and retry rather than silently dropping the event.
		appendEvent := func(targetColName string, idField string, idValue string, eventType string, build func(version int) ([]byte, error)) {
			for attempt := 1; attempt <= appendEventAttempts; attempt++ {
				lastRecords, _ := app.FindRecordsByFilter(targetColName, "app = {:app} && "+idField+" = {:id}", "-v", 1, 0, dbx.Params{"app": appId, "id": idValue})
				version := 1
				if len(lastRecords) > 0 {
					version = lastRecords[0].GetInt(FieldVersion) + 1
				}
				payload, err := build(version)
				if err != nil {
					log.Printf("[hyttahub] ERROR encoding %s: %v", eventType, err)
					return
				}
				if beforeAppendInsert != nil {
					beforeAppendInsert(targetColName, idValue, version, attempt)
				}
				if saveGenericEvent(targetColName, idField, idValue, version, base64.StdEncoding.EncodeToString(payload), eventType) == nil {
					return
				}
				log.Printf("[hyttahub] %s at v%d failed (attempt %d/%d); retrying", eventType, version, attempt, appendEventAttempts)
			}
			log.Printf("[hyttahub] ERROR giving up on %s for %s", eventType, idValue)
		}

		// Handle MarkForDeletion
		if mValue != "" {
			mBytes, err := base64.StdEncoding.DecodeString(mValue)
			if err == nil {
				mInfo := &models.MarkForDeletion{}
				if err := proto.Unmarshal(mBytes, mInfo); err == nil {
					memberId := e.Record.GetInt(FieldUserId)
					switch mInfo.DeleteReason {
					case models.MarkForDeletion_memberLeftSite:
						appendEvent(ColSiteEvents, FieldSiteId, siteId, "Site-Leave", func(v int) ([]byte, error) {
							return proto.Marshal(&models.SiteEvent{
								Version: int32(v), Author: int32(mInfo.Author),
								EventType: &models.SiteEvent_LeaveSite_{LeaveSite: &models.SiteEvent_LeaveSite{MemberId: int32(memberId)}},
							})
						})
						appendEvent(ColAccountEvents, FieldAccountId, email, "Account-Leave", func(v int) ([]byte, error) {
							return proto.Marshal(&models.AccountEvent{
								Version:   int32(v),
								EventType: &models.AccountEvent_LeaveSite{LeaveSite: siteId},
							})
						})

					case models.MarkForDeletion_memberRemovedFromSite:
						appendEvent(ColSiteEvents, FieldSiteId, siteId, "Site-Remove", func(v int) ([]byte, error) {
							return proto.Marshal(&models.SiteEvent{
								Version: int32(v), Author: int32(mInfo.Author),
								EventType: &models.SiteEvent_RemoveMember_{RemoveMember: &models.SiteEvent_RemoveMember{MemberId: int32(memberId)}},
							})
						})
						appendEvent(ColAccountEvents, FieldAccountId, email, "Account-Remove", func(v int) ([]byte, error) {
							return proto.Marshal(&models.AccountEvent{
								Version:   int32(v),
								EventType: &models.AccountEvent_RemoveSite{RemoveSite: siteId},
							})
						})
					}
				}
			}
			app.Delete(e.Record)
			
			count, _ := app.CountRecords(ColSiteUsers, dbx.NewExp("app = {:app} AND siteId = {:siteId}", dbx.Params{"app": appId, "siteId": siteId}))
			if count == 0 {
				events, _ := app.FindRecordsByFilter(ColSiteEvents, "app = {:app} && siteId = {:siteId}", "", 0, 0, dbx.Params{"app": appId, "siteId": siteId})
				for _, ev := range events {
					app.Delete(ev)
				}
				files, _ := app.FindRecordsByFilter(ColSiteFiles, "app = {:app} && siteId = {:siteId}", "", 0, 0, dbx.Params{"app": appId, "siteId": siteId})
				for _, f := range files {
					app.Delete(f)
				}
			}
		}

		// Handle Copy
		if copyValue != "" {
			copyBytes, _ := base64.StdEncoding.DecodeString(copyValue)
			copyInfo := &models.MarkForCopy{}
			if err := proto.Unmarshal(copyBytes, copyInfo); err == nil {
				newSiteId := generateId()

				srcEvents, _ := app.FindRecordsByFilter(ColSiteEvents, "app = {:app} && siteId = {:siteId}", "v", 0, 0, dbx.Params{"app": appId, "siteId": siteId})
				var siteName string
				maxV := int32(0)
				for _, srcEv := range srcEvents {
					v := srcEv.GetInt(FieldVersion)
					if copyInfo.UpToVersion > 0 && int32(v) > copyInfo.UpToVersion {
						continue
					}
					pBase64 := srcEv.GetString(FieldPayload)
					pBytes, _ := base64.StdEncoding.DecodeString(pBase64)
					event := &models.SiteEvent{}
					if err := proto.Unmarshal(pBytes, event); err == nil {
						if event.GetNewSite() != nil {
							siteName = event.GetNewSite().SiteName
						}
						if int32(v) > maxV {
							maxV = int32(v)
						}
					}
					saveGenericEvent(ColSiteEvents, FieldSiteId, newSiteId, v, pBase64, "Site-Event-Copy")
				}

				maxV++
				log.Printf("[hyttahub] COPY: Site name: %s. Creating ImportEvent (v=%d)", siteName, maxV)
				importEvent := &models.SiteEvent{
					Version: maxV, Author: copyInfo.Author,
					EventType: &models.SiteEvent_ImportEvent_{ImportEvent: &models.SiteEvent_ImportEvent{}},
				}
				ieBytes, _ := proto.Marshal(importEvent)
				saveGenericEvent(ColSiteEvents, FieldSiteId, newSiteId, int(maxV), base64.StdEncoding.EncodeToString(ieBytes), "Site-Import")

				usersCol, _ := app.FindCollectionByNameOrId(ColSiteUsers)
				userRec := core.NewRecord(usersCol)
				userRec.Set(FieldApp, appId)
				userRec.Set(FieldSiteId, newSiteId)
				userRec.Set(FieldDocId, email)
				userRec.Set(FieldUserId, copyInfo.Author)
				userRec.Set(FieldTimeStamp, time.Now().UTC().Format("2006-01-02 15:04:05.000Z"))
				app.Save(userRec)

				srcFiles, _ := app.FindRecordsByFilter(ColSiteFiles, "app = {:app} && siteId = {:siteId}", "", 0, 0, dbx.Params{"app": appId, "siteId": siteId})
				for _, srcFile := range srcFiles {
					fcol, _ := app.FindCollectionByNameOrId(ColSiteFiles)
					newFile := core.NewRecord(fcol)
					newFile.Set(FieldApp, appId)
					newFile.Set(FieldSiteId, newSiteId)
					newFile.Set(FieldDocId, srcFile.GetString(FieldDocId))
					filename := srcFile.GetString(FieldFile)
					if err := app.Save(newFile); err == nil && filename != "" {
						srcPath := filepath.Join(app.DataDir(), "storage", srcFile.BaseFilesPath(), filename)
						dstPath := filepath.Join(app.DataDir(), "storage", newFile.BaseFilesPath(), filename)

						if err := os.MkdirAll(filepath.Dir(dstPath), 0755); err == nil {
							if err := copyFileLocal(srcPath, dstPath); err == nil {
								copyFileLocal(srcPath+".attrs", dstPath+".attrs")
								app.DB().Update(newFile.Collection().Name, dbx.Params{"file": filename}, dbx.HashExp{"id": newFile.Id}).Execute()
							}
						}
					}
				}

				lastAccRecords, _ := app.FindRecordsByFilter(ColAccountEvents, "app = {:app} && accountId = {:accountId}", "-v", 1, 0, dbx.Params{"app": appId, "accountId": email})
				newAccVersion := 1
				if len(lastAccRecords) > 0 {
					newAccVersion = lastAccRecords[0].GetInt(FieldVersion) + 1
				}

				accEvent := &models.AccountEvent{
					Version:   int32(newAccVersion),
					EventType: &models.AccountEvent_CreateSite{CreateSite: newSiteId},
				}
				aeBytes, _ := proto.Marshal(accEvent)
				saveGenericEvent(ColAccountEvents, FieldAccountId, email, newAccVersion, base64.StdEncoding.EncodeToString(aeBytes), "Account-Create")
			}
			e.Record.Set("c", "")
			app.Save(e.Record)
		}
		return e.Next()
	})
}
