// Copyright (c) 2025 bjorge

import 'dart:async';
import 'dart:typed_data';

/// Restricts a collection read to records whose [field] is greater than
/// [version].
///
/// Applied by the backend where it can be, so an event log that has grown to
/// thousands of records is not transferred in full just to find the handful
/// that are new.
class VersionFilter {
  const VersionFilter({required this.field, required this.version});

  final String field;
  final int version;
}

/// What [BaseHyttaHubStorage.probeCollection] saw: how many records the
/// collection holds and the newest `t` among them.
class CollectionProbeResult {
  const CollectionProbeResult({required this.count, this.latest});

  final int count;

  /// The newest record's `t`; null for an empty collection or one without
  /// timestamps.
  final DateTime? latest;
}

abstract class BaseHyttaHubStorage {
  Future<Map<String, dynamic>?> getDocument(String path, String docId);

  /// Reads a collection.
  ///
  /// [newerThan] restricts the read to records above a version. Backends
  /// apply it server-side where they can, and callers must still tolerate a
  /// backend that does not — filter the result as well rather than assuming
  /// it has been narrowed.
  ///
  /// Note for query-planner backends: combining [newerThan] with an [orderBy]
  /// on a *different* field may be rejected (Firestore requires the first
  /// ordering to match the inequality field).
  Future<List<Map<String, dynamic>>> getCollection(
    String path, {
    String? orderBy,
    bool descending = false,
    int? limit,
    List<String>? fields,
    VersionFilter? newerThan,
  });
  Future<void> setDocument(String path, String docId, Map<String, dynamic> data);
  Future<void> updateDocument(String path, String docId, Map<String, dynamic> data);

  Stream<Map<String, Map<String, dynamic>>> listenCollection(String path);

  /// Streams events newer than the caller's current version.
  ///
  /// [lastVersion] is read whenever the stream needs to seed or re-seed —
  /// on first listen and after every reconnect — so the caller stays the
  /// single source of truth for how far it has actually got. An
  /// implementation must not cache its own copy: a version the caller has
  /// not processed yet has to be re-delivered, not assumed delivered.
  Stream<Map<int, String>> listenEvents(
    String path, {
    required int Function() lastVersion,
    required String versionField,
    required String payloadField,
  });

  /// Whether this backend's realtime streams need a periodic liveness probe.
  ///
  /// True where the transport can go stale without telling anyone
  /// (PocketBase SSE: a half-open connection, see REALTIME.md). False where
  /// there is nothing to repair: in-memory and local storage, and Firestore,
  /// whose SDK resumes its own listeners and whose [reconnectRealtime] is a
  /// no-op. `RealtimeListenerService` only schedules its healthcheck for
  /// storages that say true.
  bool get needsLivenessProbe;

  /// Reads several event logs at once: for each path in [cursors], the
  /// documents whose [versionField] is above that path's cursor.
  ///
  /// The healthcheck's read. Every path in [cursors] gets an entry, empty
  /// when nothing is newer. Backends that can query several logs in one
  /// request do so (PocketBase); the rest call [fetchEventsNewerThanEach].
  /// As with [getCollection], callers re-check the version.
  Future<Map<String, List<Map<String, dynamic>>>> fetchEventsNewerThanBatch(
    Map<String, int> cursors, {
    required String versionField,
  });

  /// A cheap metadata read of the collection at [path]: its record count and
  /// newest `t`, for the healthcheck of a collection stream that asked for
  /// one. Null where the backend has no such read or no need for it (only
  /// storages with [needsLivenessProbe] are ever asked).
  ///
  /// Only meaningful for collections whose every write refreshes `t`: an
  /// update that leaves `t` alone is invisible to the probe.
  Future<CollectionProbeResult?> probeCollection(String path);

  /// Re-establishes the realtime transport, re-seeding every active
  /// [listenCollection] and [listenEvents] stream on this backend.
  ///
  /// Callers invoke this when they have evidence the stream has gone stale —
  /// typically events that exist in storage but never arrived. Backends whose
  /// realtime layer heals itself implement this as a no-op.
  Future<void> reconnectRealtime();

  dynamic get serverTimestamp;
  bool isPermissionDenied(Object error);

  Future<void> runBatch(Future<void> Function(HyttaHubBatch batch) action);

  Future<void> uploadFile({
    required String appName,
    required String siteId,
    required String fileName,
    required String base64Data,
  });

  Future<Uint8List> getFileBytes({
    required String appName,
    required String siteId,
    required String fileName,
  });

  Future<void> deleteFiles({
    required String appName,
    required String siteId,
    required List<String> fileNames,
  });

  Future<String> getFileUrl({
    required String appName,
    required String siteId,
    required String fileName,
    int? expirationDays,
  });
  Future<List<String>> listFiles(String prefix);

  Future<void> deleteCollection(String path);
}

/// The default [BaseHyttaHubStorage.fetchEventsNewerThanBatch]: one
/// [BaseHyttaHubStorage.getCollection] per path, in parallel.
Future<Map<String, List<Map<String, dynamic>>>> fetchEventsNewerThanEach(
  BaseHyttaHubStorage storage,
  Map<String, int> cursors, {
  required String versionField,
}) async {
  final entries = cursors.entries.toList();
  final results = await Future.wait(
    entries.map(
      (e) => storage.getCollection(
        e.key,
        newerThan: VersionFilter(field: versionField, version: e.value),
      ),
    ),
  );
  return {
    for (var i = 0; i < entries.length; i++) entries[i].key: results[i],
  };
}

abstract class HyttaHubBatch {
  void setDocument(String path, String docId, Map<String, dynamic> data);
  void updateDocument(String path, String docId, Map<String, dynamic> data);
  void commit();
}
