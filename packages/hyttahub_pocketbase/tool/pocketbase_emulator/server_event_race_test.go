package main

import (
	"encoding/base64"
	"fmt"
	"testing"

	"ganigeorgiev.com/pocketbase/pocketbase/core"
	"ganigeorgiev.com/pocketbase/pocketbase/tests"
	"google.golang.org/protobuf/proto"

	"pocketbase_emulator/models"
)

// A client move that takes the version the LeaveSite hook just computed must
// not cost us the LeaveSite event: the hook retries at the next version, and
// the client's event is left untouched.
func TestLeaveSiteRetriesWhenClientWinsVersion(t *testing.T) {
	testApp, err := tests.NewTestApp(t.TempDir())
	if err != nil {
		t.Fatal(err)
	}
	defer testApp.Cleanup()

	setupCollections(testApp)
	registerAppHooks(testApp)

	appName := "testapp_race"
	siteId := "SRACE"
	email1 := "leaver@example.com"

	eventsCol, _ := testApp.FindCollectionByNameOrId(ColSiteEvents)
	insertSiteEvent := func(version int, payload string) error {
		r := core.NewRecord(eventsCol)
		r.Set(FieldApp, appName)
		r.Set(FieldSiteId, siteId)
		r.Set(FieldDocId, fmt.Sprintf("%d", version))
		r.Set(FieldVersion, version)
		r.Set(FieldPayload, payload)
		return testApp.Save(r)
	}
	for v := 1; v <= 2; v++ {
		if err := insertSiteEvent(v, fmt.Sprintf("seed-%d", v)); err != nil {
			t.Fatal(err)
		}
	}

	// Sanity: the unique index exists, so a duplicate version is rejected.
	if err := insertSiteEvent(2, "dup"); err == nil {
		t.Fatal("expected the unique (app, siteId, v) index to reject a duplicate version")
	}

	usersCol, _ := testApp.FindCollectionByNameOrId(ColSiteUsers)
	leaver := core.NewRecord(usersCol)
	leaver.Set(FieldApp, appName)
	leaver.Set(FieldSiteId, siteId)
	leaver.Set(FieldDocId, email1)
	leaver.Set(FieldUserId, 1)
	if err := testApp.Save(leaver); err != nil {
		t.Fatal(err)
	}
	stayer := core.NewRecord(usersCol)
	stayer.Set(FieldApp, appName)
	stayer.Set(FieldSiteId, siteId)
	stayer.Set(FieldDocId, "stayer@example.com")
	stayer.Set(FieldUserId, 2)
	if err := testApp.Save(stayer); err != nil {
		t.Fatal(err)
	}

	// The opponent's move lands at v3 between the hook's read and its insert.
	raced := 0
	beforeAppendInsert = func(colName, idValue string, version, attempt int) {
		if colName == ColSiteEvents && attempt == 1 {
			raced = version
			if err := insertSiteEvent(version, "client-move"); err != nil {
				t.Errorf("client move insert: %v", err)
			}
		}
	}
	defer func() { beforeAppendInsert = nil }()

	leaver.Set(FieldMarkDelete, base64.StdEncoding.EncodeToString([]byte{0x08, 0x00})) // memberLeftSite
	if err := testApp.Save(leaver); err != nil {
		t.Fatal(err)
	}

	if raced != 3 {
		t.Fatalf("expected the race at v3, got v%d", raced)
	}

	events, err := testApp.FindRecordsByFilter(ColSiteEvents, "app='testapp_race' && siteId='SRACE'", "v", 0, 0)
	if err != nil {
		t.Fatal(err)
	}
	if len(events) != 4 {
		t.Fatalf("expected 4 contiguous site events, got %d", len(events))
	}
	for i, e := range events {
		if e.GetInt(FieldVersion) != i+1 {
			t.Fatalf("event %d has version %d; versions must be contiguous", i, e.GetInt(FieldVersion))
		}
	}
	if got := events[2].GetString(FieldPayload); got != "client-move" {
		t.Errorf("v3 should still be the client's move, got %q", got)
	}

	raw, err := base64.StdEncoding.DecodeString(events[3].GetString(FieldPayload))
	if err != nil {
		t.Fatal(err)
	}
	leave := &models.SiteEvent{}
	if err := proto.Unmarshal(raw, leave); err != nil {
		t.Fatal(err)
	}
	if leave.GetLeaveSite() == nil || leave.GetLeaveSite().MemberId != 1 {
		t.Errorf("v4 should be LeaveSite for member 1, got %v", leave)
	}
	if leave.Version != 4 {
		t.Errorf("LeaveSite payload must carry its retried version 4, got %d", leave.Version)
	}

	accEvents, err := testApp.FindRecordsByFilter(ColAccountEvents, "app='testapp_race' && accountId='leaver@example.com'", "-v", 1, 0)
	if err != nil || len(accEvents) == 0 {
		t.Errorf("account LeaveSite event should have been written")
	}
}
