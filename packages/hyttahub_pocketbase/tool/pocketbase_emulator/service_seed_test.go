package main

import (
	"encoding/base64"
	"reflect"
	"testing"

	"ganigeorgiev.com/pocketbase/dbx"
	"ganigeorgiev.com/pocketbase/pocketbase/tests"
	"google.golang.org/protobuf/proto"
	"pocketbase_emulator/models"
)

func TestParseSeedApps(t *testing.T) {
	cases := []struct {
		name string
		env  string
		want []string
	}{
		{name: "empty", env: "", want: nil},
		{name: "whitespace only", env: "  ,  ", want: nil},
		{name: "single app", env: "machiavellipro_noauth", want: []string{"machiavellipro_noauth"}},
		{
			name: "multiple apps with whitespace and duplicates",
			env:  " machiavellipro_noauth , machiavellifree_noauth , machiavellipro_noauth , ",
			want: []string{"machiavellipro_noauth", "machiavellifree_noauth"},
		},
	}

	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			got := parseSeedAppsEnv(tc.env)
			if !reflect.DeepEqual(got, tc.want) {
				t.Errorf("parseSeedAppsEnv(%q) = %#v, want %#v", tc.env, got, tc.want)
			}
		})
	}
}

func TestSeedInitialServiceDataMultipleApps(t *testing.T) {
	testApp, err := tests.NewTestApp(t.TempDir())
	if err != nil {
		t.Fatal(err)
	}
	defer testApp.Cleanup()

	setupCollections(testApp)

	const (
		expectedEmail = "admin@example.com"
		expectedSvc   = "status"
	)
	expectedApps := []string{"machiavellipro_noauth", "machiavellifree_noauth"}

	// 1. Run seedInitialServiceData on a fresh database with multiple apps (including whitespace/duplicates)
	if err := seedInitialServiceData(testApp, []string{" machiavellipro_noauth ", "machiavellifree_noauth", "machiavellipro_noauth"}, " admin@example.com "); err != nil {
		t.Fatalf("seedInitialServiceData failed: %v", err)
	}

	// 2. Verify user exists in "users" collection
	user, err := testApp.FindAuthRecordByEmail("users", expectedEmail)
	if err != nil || user == nil {
		t.Fatalf("expected user %s to be created in users collection: %v", expectedEmail, err)
	}
	if user.Email() != expectedEmail {
		t.Errorf("expected user email %s, got %s", expectedEmail, user.Email())
	}

	instances := make(map[string]string, len(expectedApps))

	for _, expectedApp := range expectedApps {
		// 3. Verify service user exists in hyttahub_service_users
		serviceUsers, err := testApp.FindRecordsByFilter(
			ColServiceUsers,
			"app = {:app} && serviceId = {:serviceId} && doc_id = {:doc_id}",
			"",
			10,
			0,
			dbx.Params{
				"app":       expectedApp,
				"serviceId": expectedSvc,
				"doc_id":    expectedEmail,
			},
		)
		if err != nil {
			t.Fatalf("failed to query service users for %s: %v", expectedApp, err)
		}
		if len(serviceUsers) != 1 {
			t.Fatalf("expected 1 service user record for %s, got %d", expectedApp, len(serviceUsers))
		}
		su := serviceUsers[0]
		if su.GetString(FieldApp) != expectedApp {
			t.Errorf("expected app %s, got %s", expectedApp, su.GetString(FieldApp))
		}
		if su.GetString(FieldServiceId) != expectedSvc {
			t.Errorf("expected serviceId %s, got %s", expectedSvc, su.GetString(FieldServiceId))
		}
		if su.GetString(FieldDocId) != expectedEmail {
			t.Errorf("expected doc_id %s, got %s", expectedEmail, su.GetString(FieldDocId))
		}
		if su.GetInt(FieldUserId) != 1 {
			t.Errorf("expected u=1 for %s, got %d", expectedApp, su.GetInt(FieldUserId))
		}
		if su.GetString(FieldTimeStamp) == "" {
			t.Errorf("expected non-empty timestamp for %s", expectedApp)
		}

		// 4. Verify initial event v1 exists in hyttahub_service_events
		events, err := testApp.FindRecordsByFilter(
			ColServiceEvents,
			"app = {:app} && serviceId = {:serviceId} && doc_id = {:doc_id}",
			"",
			10,
			0,
			dbx.Params{
				"app":       expectedApp,
				"serviceId": expectedSvc,
				"doc_id":    "1",
			},
		)
		if err != nil {
			t.Fatalf("failed to query service events for %s: %v", expectedApp, err)
		}
		if len(events) != 1 {
			t.Fatalf("expected 1 service event record for %s, got %d", expectedApp, len(events))
		}
		evtRec := events[0]
		if evtRec.GetInt(FieldVersion) != 1 {
			t.Errorf("expected version 1 for %s, got %d", expectedApp, evtRec.GetInt(FieldVersion))
		}
		payloadBase64 := evtRec.GetString(FieldPayload)
		if payloadBase64 == "" {
			t.Fatalf("expected non-empty payload for %s", expectedApp)
		}

		pBytes, err := base64.StdEncoding.DecodeString(payloadBase64)
		if err != nil {
			t.Fatalf("failed to decode base64 payload for %s: %v", expectedApp, err)
		}

		eventObj := &models.ServiceEvent{}
		if err := proto.Unmarshal(pBytes, eventObj); err != nil {
			t.Fatalf("failed to unmarshal protobuf ServiceEvent for %s: %v", expectedApp, err)
		}
		if eventObj.Version != 1 {
			t.Errorf("expected protobuf version 1 for %s, got %d", expectedApp, eventObj.Version)
		}
		if eventObj.Author != 1 {
			t.Errorf("expected protobuf author 1 for %s, got %d", expectedApp, eventObj.Author)
		}
		initialEvt := eventObj.GetInitialEvent()
		if initialEvt == nil {
			t.Fatalf("expected initial event in protobuf for %s, got nil", expectedApp)
		}
		if initialEvt.AppName != expectedApp {
			t.Errorf("expected initialEvent.appName %s, got %s", expectedApp, initialEvt.AppName)
		}
		if initialEvt.AppId != expectedApp {
			t.Errorf("expected initialEvent.appId %s, got %s", expectedApp, initialEvt.AppId)
		}
		if initialEvt.Alias != "Admin" {
			t.Errorf("expected initialEvent.alias Admin for %s, got %s", expectedApp, initialEvt.Alias)
		}
		if initialEvt.Instance == "" {
			t.Errorf("expected non-empty instance id for %s", expectedApp)
		}
		instances[expectedApp] = initialEvt.Instance
	}

	if instances["machiavellipro_noauth"] == instances["machiavellifree_noauth"] {
		t.Errorf("expected distinct instance IDs per app, got identical %s", instances["machiavellipro_noauth"])
	}

	// 5. Test Idempotency & Incremental Seeding: re-run with existing apps plus a third app
	expandedApps := append(expectedApps, "tictactoe_noauth")
	if err := seedInitialServiceData(testApp, expandedApps, expectedEmail); err != nil {
		t.Fatalf("second seedInitialServiceData call failed: %v", err)
	}

	for _, expectedApp := range expandedApps {
		usersCount, err := testApp.CountRecords(ColServiceUsers, dbx.NewExp("app = {:app} AND serviceId = {:serviceId}", dbx.Params{
			"app":       expectedApp,
			"serviceId": expectedSvc,
		}))
		if err != nil || usersCount != 1 {
			t.Errorf("expected exactly 1 service user for %s after second run, got %d (err: %v)", expectedApp, usersCount, err)
		}

		eventsCount, err := testApp.CountRecords(ColServiceEvents, dbx.NewExp("app = {:app} AND serviceId = {:serviceId}", dbx.Params{
			"app":       expectedApp,
			"serviceId": expectedSvc,
		}))
		if err != nil || eventsCount != 1 {
			t.Errorf("expected exactly 1 service event for %s after second run, got %d (err: %v)", expectedApp, eventsCount, err)
		}
	}
}

func TestSeedInitialServiceDataEmptyList(t *testing.T) {
	testApp, err := tests.NewTestApp(t.TempDir())
	if err != nil {
		t.Fatal(err)
	}
	defer testApp.Cleanup()

	setupCollections(testApp)

	if err := seedInitialServiceData(testApp, nil, "admin@example.com"); err != nil {
		t.Fatalf("seedInitialServiceData(nil) failed: %v", err)
	}

	usersCount, err := testApp.CountRecords(ColServiceUsers)
	if err != nil || usersCount != 0 {
		t.Errorf("expected 0 service users when no apps configured, got %d (err: %v)", usersCount, err)
	}

	eventsCount, err := testApp.CountRecords(ColServiceEvents)
	if err != nil || eventsCount != 0 {
		t.Errorf("expected 0 service events when no apps configured, got %d (err: %v)", eventsCount, err)
	}
}

func TestSeedInitialServiceDataEmptyUser(t *testing.T) {
	testApp, err := tests.NewTestApp(t.TempDir())
	if err != nil {
		t.Fatal(err)
	}
	defer testApp.Cleanup()

	setupCollections(testApp)

	if err := seedInitialServiceData(testApp, []string{"machiavellipro_noauth"}, "   "); err != nil {
		t.Fatalf("seedInitialServiceData with empty user failed: %v", err)
	}

	usersCount, err := testApp.CountRecords(ColServiceUsers)
	if err != nil || usersCount != 0 {
		t.Errorf("expected 0 service users when no seed user configured, got %d (err: %v)", usersCount, err)
	}

	eventsCount, err := testApp.CountRecords(ColServiceEvents)
	if err != nil || eventsCount != 0 {
		t.Errorf("expected 0 service events when no seed user configured, got %d (err: %v)", eventsCount, err)
	}
}

func TestBatchApiEnabledOnFreshDatabase(t *testing.T) {
	testApp, err := tests.NewTestApp(t.TempDir())
	if err != nil {
		t.Fatal(err)
	}
	defer testApp.Cleanup()

	batch := testApp.Settings().Batch
	if !batch.Enabled {
		t.Fatalf("expected PocketBase batch API to be enabled on fresh database, got false")
	}
	if batch.MaxRequests <= 0 {
		t.Errorf("expected positive batch MaxRequests, got %d", batch.MaxRequests)
	}
	if batch.Timeout <= 0 {
		t.Errorf("expected positive batch Timeout, got %d", batch.Timeout)
	}
}
