// Copyright (c) 2025 bjorge

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:pocketbase/pocketbase.dart';
import 'package:http/http.dart' as http;
import 'package:hyttahub/storage/base_hyttahub_storage.dart';
import 'package:hyttahub/collection_paths.dart' show docTimeStamp;

/// Returns true if [s] is already a valid PocketBase collection name segment
/// (only letters, digits, underscores — no encoding needed).
bool _isSafeSegment(String s) => RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(s);

/// Encodes a single path segment into a valid PocketBase identifier.
///
/// Safe segments (e.g. `hyttahub`, `site_events`) are returned unchanged.
/// Others (e.g. email addresses like `user@example.com`) are base64url-encoded
/// (RFC 4648 §5), with `=` padding stripped and `-` replaced by `_`. An `e`
/// prefix is added to mark encoded segments and guarantee a letter start.
String _encodeSegment(String segment) {
  if (_isSafeSegment(segment)) return segment;
  final b64 = base64Url
      .encode(utf8.encode(segment))
      .replaceAll('=', '')
      .replaceAll('-', '_');
  return 'e$b64';
}

/// Encodes a hyttahub path into a valid PocketBase collection name.
///
/// Splits on `/` and encodes each segment with [_encodeSegment]. Safe segments
/// pass through unchanged; segments with special chars (emails, etc.) are
/// base64url-encoded. Segments are joined with `__`.
///
/// Example:
///   `hyttahub/tictactoe/accounts/user@example.com/account_events`
///   → `hyttahub__tictactoe__accounts__edXNlckBleGFtcGxlLmNvbQ__account_events`
String encodePath(String path) =>
    path.split('/').map(_encodeSegment).join('__');

/// Information extracted from a hierarchical HyttaHub collection path
/// to map it to a flat collection structure with app and parent IDs.
class PathInfo {
  final String collection;
  final String app;
  final String? siteId;
  final String? accountId;
  final String? serviceId;

  PathInfo({
    required this.collection,
    required this.app,
    this.siteId,
    this.accountId,
    this.serviceId,
  });

  /// Custom path parsers registered by consumers to handle application-specific flat collections.
  static final List<PathInfo? Function(String path)> customParsers = [];

  /// Introspects the hierarchical path and returns the mapped [PathInfo]
  /// with the appropriate flat collection name, app field, and parent IDs.
  static PathInfo parse(String path) {
    for (final parser in customParsers) {
      final info = parser(path);
      if (info != null) return info;
    }

    final segments = path.split('/').where((s) => s.isNotEmpty).toList();
    if (segments.length >= 3 && segments[0] == 'hyttahub') {
      final app = segments[1];
      if (segments.length == 3 && segments[2] == 'beta_users') {
        return PathInfo(
          collection: 'hyttahub_beta_users',
          app: app,
        );
      }
      if (segments.length == 4 && segments[2] == 'services') {
        final id = segments[3];
        return PathInfo(
          collection: 'hyttahub_beta_users',
          app: app,
          serviceId: id,
        );
      }
      if (segments.length >= 5) {
        final type = segments[2]; // 'sites', 'accounts', 'services'
        final id = segments[3];
        final sub = segments[4];

        if (type == 'sites') {
          if (sub == 'site_users') {
            return PathInfo(collection: 'hyttahub_site_users', app: app, siteId: id);
          } else if (sub == 'site_events') {
            return PathInfo(collection: 'hyttahub_site_events', app: app, siteId: id);
          } else if (sub == 'site_files') {
            return PathInfo(collection: 'hyttahub_site_files', app: app, siteId: id);
          }
        } else if (type == 'accounts' && sub == 'account_events') {
          return PathInfo(collection: 'hyttahub_account_events', app: app, accountId: id);
        } else if (type == 'services') {
          if (sub == 'service_users') {
            return PathInfo(collection: 'hyttahub_service_users', app: app, serviceId: id);
          } else if (sub == 'service_events') {
            return PathInfo(collection: 'hyttahub_service_events', app: app, serviceId: id);
          } else if (sub == 'beta_users') {
            return PathInfo(collection: 'hyttahub_beta_users', app: app, serviceId: id);
          }
        }
      }
    }
    // Fallback if the path format doesn't match standard HyttaHub schemas
    return PathInfo(
      collection: encodePath(path),
      app: segments.length > 1 ? segments[1] : 'unknown',
    );
  }

  /// Generates the PocketBase filter string restricting records to this path.
  String get filter {
    final parts = ['app = "$app"'];
    if (siteId != null) parts.add('siteId = "$siteId"');
    if (accountId != null) parts.add('accountId = "$accountId"');
    if (serviceId != null) parts.add('serviceId = "$serviceId"');
    return parts.join(' && ');
  }

  /// Returns the fields needed to be stored in the record to represent the path.
  Map<String, dynamic> get fields {
    return {
      'app': app,
      if (siteId != null) 'siteId': siteId,
      if (accountId != null) 'accountId': accountId,
      if (serviceId != null) 'serviceId': serviceId,
    };
  }
}

/// A [BaseHyttaHubStorage] implementation backed by PocketBase.
///
/// **ID mapping**: PocketBase requires record IDs to be exactly 15 alphanumeric
/// characters. HyttaHub uses arbitrary strings (emails, version numbers) as
/// document IDs. This class stores the application-level ID in a `doc_id` text
/// field and looks up records by filter rather than by PocketBase primary key.
///
/// **Path encoding**: Paths are mapped to a set of flat, static collections
/// (e.g., `hyttahub_site_events`) using [PathInfo.parse] with the dynamic parts
/// of the path extracted as separate indexed fields (e.g. `app`, `siteId`).
///
/// **Real-time**: [listenCollection] and [listenEvents] use PocketBase SSE with
/// client-side filtering matching the requested [PathInfo].
///
/// **Batching**: Uses PocketBase's batch service (`createBatch()`) to execute
/// queued operations transactionally in a single HTTP batch request.
class PocketbaseHyttaHubStorage implements BaseHyttaHubStorage {
  PocketbaseHyttaHubStorage({required PocketBase client}) : _client = client;

  final PocketBase _client;

  // ── Internal helpers ─────────────────────────────────────────────────────

  /// Returns true when the PocketBase error indicates a collection does not
  /// exist. PocketBase returns 400 "Missing collection context" (not 404) when
  /// a collection name is valid but the table hasn't been created yet. We also
  /// treat a plain 404 as missing, which covers deleted/typo'd names.
  bool _isCollectionNotFound(ClientException e) {
    if (e.statusCode == 404) return true;
    if (e.statusCode == 400) {
      final msg = (e.response['message'] as String? ?? '').toLowerCase();
      return msg.contains('missing collection') ||
          msg.contains('collection context') ||
          msg.contains('missing or invalid collection context');
    }
    return false;
  }

  /// Finds the PocketBase record for a given [PathInfo] and application [docId].
  /// Returns `null` if no record with `doc_id = docId` exists, or if the
  /// collection itself does not exist yet.
  Future<RecordModel?> _findRecord(PathInfo info, String docId) async {
    try {
      final filter = '${info.filter} && doc_id = "${_esc(docId)}"';
      final results = await _client
          .collection(info.collection)
          .getFullList(filter: filter);
      return results.isEmpty ? null : results.first;
    } on ClientException catch (e) {
      if (_isCollectionNotFound(e)) {
        if (kDebugMode) {
          print('[PB] _findRecord col=${info.collection} not found (${e.statusCode})');
        }
        return null;
      }
      rethrow;
    }
  }

  /// Minimal escaping for PocketBase filter string values.
  /// Escapes backslashes and double-quotes to prevent injection.
  String _esc(String value) =>
      value.replaceAll(r'\', r'\\').replaceAll('"', r'\"');

  /// Builds the PocketBase filter for [info], narrowed by [newerThan].
  ///
  /// The version bound goes server-side so a long event log is not shipped in
  /// full on every seed, reconnect and gap fill. The field name is a bare
  /// identifier in the filter expression and so cannot be quoted the way
  /// [_esc] handles values — it is rejected outright if it is not a plain
  /// identifier.
  String _filterFor(PathInfo info, VersionFilter? newerThan) {
    if (newerThan == null) return info.filter;
    if (!_isSafeSegment(newerThan.field)) {
      throw ArgumentError.value(
        newerThan.field,
        'newerThan.field',
        'must be a plain identifier to be used in a PocketBase filter',
      );
    }
    return '${info.filter} && ${newerThan.field} > ${newerThan.version}';
  }

  // ── Document access ──────────────────────────────────────────────────────

  @override
  Future<Map<String, dynamic>?> getDocument(String path, String docId) async {
    final info = PathInfo.parse(path);
    final record = await _findRecord(info, docId);
    return record?.toJson();
  }

  @override
  Future<List<Map<String, dynamic>>> getCollection(
    String path, {
    String? orderBy,
    bool descending = false,
    int? limit,
    List<String>? fields,
    VersionFilter? newerThan,
  }) async {
    final info = PathInfo.parse(path);
    final sort = orderBy != null ? '${descending ? '-' : '+'}$orderBy' : null;
    final fieldsStr = fields != null && fields.isNotEmpty ? fields.join(',') : null;
    final filter = _filterFor(info, newerThan);
    try {
      if (limit != null) {
        final result = await _client
            .collection(info.collection)
            .getList(
              page: 1,
              perPage: limit,
              sort: sort,
              filter: filter,
              fields: fieldsStr,
            );
        return result.items.map((r) => r.toJson()).toList();
      }
      final records = await _client
          .collection(info.collection)
          .getFullList(
            sort: sort,
            filter: filter,
            fields: fieldsStr,
          );
      return records.map((r) => r.toJson()).toList();
    } on ClientException catch (e) {
      if (_isCollectionNotFound(e)) return [];
      rethrow;
    }
  }

  @override
  Future<void> setDocument(
    String path,
    String docId,
    Map<String, dynamic> data,
  ) async {
    final info = PathInfo.parse(path);
    if (kDebugMode) {
      print('[PB] setDocument path=$path col=${info.collection} docId=$docId data=$data');
    }
    try {
      if (kDebugMode) print('[PB] setDocument → create');
      await _client.collection(info.collection).create(body: {
        'doc_id': docId,
        ...info.fields,
        ...data,
      });
      if (kDebugMode) print('[PB] setDocument ✓ col=${info.collection} docId=$docId');
    } on ClientException catch (e) {
      if (kDebugMode) {
        print(
          '[PB] setDocument ✗ col=${info.collection} docId=$docId status=${e.statusCode} msg=${e.response}',
        );
      }
      rethrow;
    }
  }

  @override
  Future<void> updateDocument(
    String path,
    String docId,
    Map<String, dynamic> data,
  ) async {
    final info = PathInfo.parse(path);
    final existing = await _findRecord(info, docId);
    if (existing == null) {
      throw Exception('Document not found: $path/$docId');
    }
    await _client.collection(info.collection).update(existing.id, body: data);
  }

  @override
  Future<void> deleteCollection(String path) async {
    final info = PathInfo.parse(path);
    try {
      final records = await _client.collection(info.collection).getFullList(filter: info.filter);
      for (final record in records) {
        await _client.collection(info.collection).delete(record.id);
      }
    } on ClientException catch (e) {
      if (_isCollectionNotFound(e)) {
        return; // collection doesn't exist — nothing to delete
      }
      rethrow;
    }
  }

  // ── Real-time ────────────────────────────────────────────────────────────

  static final Expando<ClientRealtimeState> _clientStates =
      Expando<ClientRealtimeState>();

  ClientRealtimeState get _realtimeState =>
      _clientStates[_client] ??= ClientRealtimeState(_client);

  /// Tears down the shared PocketBase SSE connection (`_client.realtime`) by
  /// unsubscribing all topics, and then triggers every active listener across
  /// all [PocketbaseHyttaHubStorage] instances sharing [_client] to re-seed
  /// and re-subscribe on a fresh `GET /api/realtime` connection.
  ///
  /// Because the PocketBase Dart SDK shares a single `SseClient` across all
  /// subscriptions and only closes it when all topics are removed, one
  /// listener re-subscribing on its own would reuse the existing dead
  /// `SseClient`. The teardown has to be client-wide, which is why this is
  /// not something an individual stream can do for itself.
  @override
  Future<void> reconnectRealtime() => _realtimeState.forceReconnect();

  /// SSE can go half-open without an error (REALTIME.md): probe it.
  @override
  bool get needsLivenessProbe => true;

  /// Paths per probe request. Each adds one `(id && v > n)` clause to the
  /// filter, which travels in the URL.
  static const int probeChunkSize = 20;

  /// Page size of a probe request. A healthy tick returns no items; a chunk
  /// that fills the page falls back to per-path reads.
  static const int probePageSize = 200;

  /// One `GET` per flat table (and app) for up to [probeChunkSize] paths:
  ///
  ///     app = "…" && ((siteId = "A" && v > 42) || (siteId = "B" && v > 17))
  ///
  /// served by the unique `(app, parentId, v)` index. Paths that do not map
  /// to a parent ID, and chunks that hit the page size, are read one by one.
  @override
  Future<Map<String, List<Map<String, dynamic>>>> fetchEventsNewerThanBatch(
    Map<String, int> cursors, {
    required String versionField,
  }) async {
    if (!_isSafeSegment(versionField)) {
      throw ArgumentError.value(
        versionField,
        'versionField',
        'must be a plain identifier to be used in a PocketBase filter',
      );
    }
    final result = <String, List<Map<String, dynamic>>>{
      for (final path in cursors.keys) path: <Map<String, dynamic>>[],
    };
    final singles = <String, int>{};
    final groups = <String, List<_ProbeTarget>>{};
    cursors.forEach((path, cursor) {
      final target = _ProbeTarget.of(path, cursor);
      if (target == null) {
        singles[path] = cursor;
      } else {
        groups.putIfAbsent(target.groupKey, () => []).add(target);
      }
    });

    for (final group in groups.values) {
      for (var i = 0; i < group.length; i += probeChunkSize) {
        final chunk = group.sublist(
          i,
          i + probeChunkSize > group.length ? group.length : i + probeChunkSize,
        );
        final info = chunk.first.info;
        final clauses = chunk
            .map(
              (t) => '(${t.idField} = "${_esc(t.id)}" && '
                  '$versionField > ${t.cursor})',
            )
            .join(' || ');
        final filter = 'app = "${_esc(info.app)}" && ($clauses)';
        try {
          final page = await _client
              .collection(info.collection)
              .getList(
                page: 1,
                perPage: probePageSize,
                filter: filter,
                sort: '+$versionField',
              );
          if (page.totalItems > page.items.length) {
            // More missed than one page holds: read those paths in full.
            for (final t in chunk) {
              singles[t.path] = t.cursor;
            }
            continue;
          }
          final byId = {for (final t in chunk) t.id: t};
          for (final record in page.items) {
            final doc = record.toJson();
            final target = byId[doc[chunk.first.idField]];
            if (target != null) result[target.path]!.add(doc);
          }
        } on ClientException catch (e) {
          if (_isCollectionNotFound(e)) continue;
          rethrow;
        }
      }
    }

    if (singles.isNotEmpty) {
      result.addAll(
        await fetchEventsNewerThanEach(
          this,
          singles,
          versionField: versionField,
        ),
      );
    }
    return result;
  }

  /// One `GET` for a single record's `id,t`, newest first: `totalItems` is
  /// the count, and the record's `t` the newest timestamp.
  @override
  Future<CollectionProbeResult?> probeCollection(String path) async {
    final info = PathInfo.parse(path);
    final result = await _client
        .collection(info.collection)
        .getList(
          page: 1,
          perPage: 1,
          sort: '-$docTimeStamp',
          filter: info.filter,
          fields: 'id,$docTimeStamp',
        );
    DateTime? latest;
    if (result.items.isNotEmpty) {
      latest = DateTime.tryParse(
        result.items.first.getStringValue(docTimeStamp),
      );
    }
    return CollectionProbeResult(count: result.totalItems, latest: latest);
  }

  @override
  Stream<Map<String, Map<String, dynamic>>> listenCollection(String path) {
    final info = PathInfo.parse(path);
    final controller = StreamController<Map<String, Map<String, dynamic>>>();
    final rtState = _realtimeState;
    Map<String, Map<String, dynamic>> currentData = {};
    // Holds the per-subscription unsubscribe function returned by PocketBase.
    Future<void> Function()? unsubscribeFn;
    bool isSettingUp = false;
    bool restartRequested = false;

    Future<void> connect() async {
      // Clean up previous subscription before recreating
      try {
        await unsubscribeFn?.call();
      } catch (_) {}
      unsubscribeFn = null;

      while (!controller.isClosed) {
        try {
          final initial = await getCollection(path);
          currentData = _toDocIdMap(initial);
          if (!controller.isClosed) controller.add(Map.from(currentData));

          if (kDebugMode) {
            print('[PB] listenCollection subscribe col=${info.collection}');
          }

          final unsub = await _client.collection(info.collection).subscribe('*', (event) async {
            if (controller.isClosed) return;
            final record = event.record;
            if (record != null) {
              // Client-side filtering matching the requested PathInfo
              final recApp = record.getStringValue('app');
              if (recApp != info.app) return;
              if (info.siteId != null && record.getStringValue('siteId') != info.siteId) return;
              if (info.accountId != null && record.getStringValue('accountId') != info.accountId) return;
              if (info.serviceId != null && record.getStringValue('serviceId') != info.serviceId) return;

              if (kDebugMode) {
                print(
                  '[PB] listenCollection SSE event col=${info.collection} action=${event.action}',
                );
              }
              final doc = record.toJson();
              final docId = (doc['doc_id'] ?? doc['id']) as String?;
              if (docId != null) {
                if (event.action == 'create' || event.action == 'update') {
                  currentData[docId] = doc;
                } else if (event.action == 'delete') {
                  currentData.remove(docId);
                }
                controller.add(Map.from(currentData));
                return;
              }
            }

            // Fallback to full fetch if record data is missing or invalid
            final updated = await getCollection(path);
            currentData = _toDocIdMap(updated);
            controller.add(Map.from(currentData));
          }, filter: info.filter);

          if (controller.isClosed) {
            await unsub();
            break;
          }
          unsubscribeFn = unsub;
          break;
        } catch (e) {
          if (e is ClientException) {
            if (e.statusCode == 400 || e.statusCode == 401 || e.statusCode == 403) {
              rethrow;
            }
            if (_isCollectionNotFound(e)) {
              // Collection does not exist yet. Wait a bit and retry.
              await Future.delayed(const Duration(milliseconds: 500));
              continue;
            }
          }
          if (kDebugMode) {
            print('[PB] listenCollection transient error: $e. Retrying in 2s...');
          }
          await Future.delayed(const Duration(seconds: 2));
          continue;
        }
      }
    }

    Future<void> setup() async {
      if (isSettingUp) {
        // A reconnect arrived while this listener was still connecting.
        // Dropping it would leave the listener holding a subscription that
        // forceReconnect has already torn down, with nothing to retrigger it.
        restartRequested = true;
        return;
      }
      isSettingUp = true;
      try {
        do {
          restartRequested = false;
          await connect();
        } while (restartRequested && !controller.isClosed);
      } finally {
        // Reset even when connect() rethrows an auth error, so a later
        // reconnect is not silently swallowed by the isSettingUp guard.
        isSettingUp = false;
      }
    }

    Future<bool> refreshOnly() async {
      // A setup in flight is already re-seeding; nothing to refresh.
      if (isSettingUp || controller.isClosed) return true;
      try {
        final updated = await getCollection(path);
        currentData = _toDocIdMap(updated);
        if (!controller.isClosed) {
          controller.add(Map.from(currentData));
        }
        return true;
      } catch (e) {
        if (kDebugMode) {
          print('[PB] listenCollection refresh failed col=${info.collection}: $e');
        }
        return false;
      }
    }

    Future<void> triggerSetup() {
      return setup().catchError((Object e, StackTrace st) {
        if (!controller.isClosed) {
          controller.addError(e, st);
        }
      });
    }

    rtState.registerListener(restart: triggerSetup, refresh: refreshOnly);
    triggerSetup();

    controller.onCancel = () async {
      rtState.unregisterListener(restart: triggerSetup, refresh: refreshOnly);
      if (kDebugMode) {
        print('[PB] listenCollection cancel col=${info.collection} — calling unsubscribe');
      }
      try {
        await unsubscribeFn?.call();
      } catch (_) {}
    };
    return controller.stream;
  }

  /// Converts a list of records into a map keyed by `doc_id`
  /// (falling back to the PocketBase `id` if `doc_id` is absent).
  Map<String, Map<String, dynamic>> _toDocIdMap(
    List<Map<String, dynamic>> docs,
  ) {
    return {
      for (final doc in docs)
        if ((doc['doc_id'] ?? doc['id']) != null)
          (doc['doc_id'] ?? doc['id']) as String: doc,
    };
  }

  @override
  Stream<Map<int, String>> listenEvents(
    String path, {
    required int Function() lastVersion,
    required String versionField,
    required String payloadField,
  }) {
    final info = PathInfo.parse(path);
    final controller = StreamController<Map<int, String>>();
    final rtState = _realtimeState;
    Future<void> Function()? unsubscribeFn;
    bool isSettingUp = false;
    bool restartRequested = false;

    Future<void> connect() async {
      // Clean up previous subscription before recreating
      try {
        await unsubscribeFn?.call();
      } catch (_) {}
      unsubscribeFn = null;

      while (!controller.isClosed) {
        try {
          // The floor the seed must be built from, captured before
          // subscribing: the handler can advance the caller's version while
          // the seed fetch is in flight, and seeding from the newer value
          // would drop everything the snapshot still has to deliver.
          final seedFloor = lastVersion();

          if (kDebugMode) {
            print('[PB] listenEvents subscribe col=${info.collection}');
          }

          // Subscribe *before* seeding. An event written while the seed
          // fetch is in flight is absent from the snapshot, so if it were
          // also written before the subscription existed it would be lost
          // for good: every later refetch filters on the caller's version,
          // which subsequent events push past the hole. Subscribing first
          // closes that window — the overlap is re-emitted by the seed and
          // the consumer de-duplicates.
          final unsub = await _client.collection(info.collection).subscribe('*', (event) async {
            if (controller.isClosed) return;

            final record = event.record;
            if (record != null) {
              // Client-side filtering matching the requested PathInfo
              final recApp = record.getStringValue('app');
              if (recApp != info.app) return;
              if (info.siteId != null && record.getStringValue('siteId') != info.siteId) return;
              if (info.accountId != null && record.getStringValue('accountId') != info.accountId) return;
              if (info.serviceId != null && record.getStringValue('serviceId') != info.serviceId) return;

              if (kDebugMode) {
                print('[PB] listenEvents SSE event col=${info.collection} action=${event.action}');
              }
              final doc = record.toJson();
              final rawVersion = doc[versionField];
              final payload = doc[payloadField];
              if (rawVersion is num && payload is String) {
                // The record carried everything we need. Emit it if it is
                // new to the caller and stop either way — falling through on
                // a duplicate would refetch the whole collection to learn
                // nothing.
                final version = rawVersion.toInt();
                if (version > lastVersion()) {
                  if (kDebugMode) {
                    print(
                      '[PB] listenEvents incremental update col=${info.collection} version=$version',
                    );
                  }
                  controller.add({version: payload});
                }
                return;
              }
            }

            // The event carried no usable record, so fall back to a full read.
            final floor = lastVersion();
            final all = await getCollection(
              path,
              newerThan: VersionFilter(field: versionField, version: floor),
            );
            final events = _buildEventMap(
              all,
              floor,
              versionField,
              payloadField,
            );
            if (kDebugMode) {
              print(
                '[PB] listenEvents fallback update col=${info.collection} newEvents=${events.keys.toList()}',
              );
            }
            if (events.isNotEmpty) {
              controller.add(events);
            }
          }, filter: info.filter);

          if (controller.isClosed) {
            await unsub();
            break;
          }
          unsubscribeFn = unsub;

          final initial = await getCollection(
            path,
            newerThan: VersionFilter(field: versionField, version: seedFloor),
          );
          final seed = _buildEventMap(
            initial,
            seedFloor,
            versionField,
            payloadField,
          );
          if (kDebugMode) {
            print(
              '[PB] listenEvents col=${info.collection} seed=${seed.keys.toList()} lastVersion=$seedFloor',
            );
          }
          if (seed.isNotEmpty && !controller.isClosed) {
            controller.add(seed);
          }
          break;
        } catch (e) {
          // The seed fetch may have failed after the subscription was
          // established; drop it so the retry starts from a clean slate.
          try {
            await unsubscribeFn?.call();
          } catch (_) {}
          unsubscribeFn = null;

          if (e is ClientException) {
            if (e.statusCode == 400 || e.statusCode == 401 || e.statusCode == 403) {
              rethrow;
            }
            if (_isCollectionNotFound(e)) {
              await Future.delayed(const Duration(milliseconds: 500));
              continue;
            }
          }
          if (kDebugMode) {
            print('[PB] listenEvents transient error: $e. Retrying in 2s...');
          }
          await Future.delayed(const Duration(seconds: 2));
          continue;
        }
      }
    }

    Future<void> setup() async {
      if (isSettingUp) {
        // A reconnect arrived while this listener was still connecting.
        // Dropping it would leave the listener holding a subscription that
        // forceReconnect has already torn down, with nothing to retrigger it.
        restartRequested = true;
        return;
      }
      isSettingUp = true;
      try {
        do {
          restartRequested = false;
          await connect();
        } while (restartRequested && !controller.isClosed);
      } finally {
        // Reset even when connect() rethrows an auth error, so a later
        // reconnect is not silently swallowed by the isSettingUp guard.
        isSettingUp = false;
      }
    }

    Future<bool> refreshOnly() async {
      // A setup in flight is already re-seeding; nothing to refresh.
      if (isSettingUp || controller.isClosed) return true;
      try {
        final floor = lastVersion();
        final all = await getCollection(
          path,
          newerThan: VersionFilter(field: versionField, version: floor),
        );
        final events = _buildEventMap(
          all,
          floor,
          versionField,
          payloadField,
        );
        if (events.isNotEmpty && !controller.isClosed) {
          controller.add(events);
        }
        return true;
      } catch (e) {
        if (kDebugMode) {
          print('[PB] listenEvents refresh failed col=${info.collection}: $e');
        }
        return false;
      }
    }

    Future<void> triggerSetup() {
      return setup().catchError((Object e, StackTrace st) {
        if (!controller.isClosed) {
          controller.addError(e, st);
        }
      });
    }

    rtState.registerListener(restart: triggerSetup, refresh: refreshOnly);
    triggerSetup();

    controller.onCancel = () async {
      rtState.unregisterListener(restart: triggerSetup, refresh: refreshOnly);
      if (kDebugMode) {
        print('[PB] listenEvents cancel col=${info.collection} — calling unsubscribe');
      }
      try {
        await unsubscribeFn?.call();
      } catch (_) {}
    };
    return controller.stream;
  }

  Map<int, String> _buildEventMap(
    List<Map<String, dynamic>> docs,
    int lastVersion,
    String versionField,
    String payloadField,
  ) {
    final events = <int, String>{};
    for (final doc in docs) {
      try {
        final version = (doc[versionField] as num).toInt();
        final payload = doc[payloadField] as String;
        if (version > lastVersion) events[version] = payload;
      } catch (_) {
        // Skip malformed documents.
      }
    }
    return events;
  }

  // ── Misc ─────────────────────────────────────────────────────────────────

  @override
  dynamic get serverTimestamp => '@now';

  @override
  bool isPermissionDenied(Object error) =>
      error is ClientException && error.statusCode == 403;

  @override
  Future<void> runBatch(
    Future<void> Function(HyttaHubBatch batch) action,
  ) async {
    final batch = PocketbaseHyttaHubBatch(this);
    await action(batch);
    await batch.executeAll();
  }

  // ── File operations ───────────────────────────────────────────────────────

  /// Returns the PathInfo for the site files collection.
  PathInfo _filesPathInfo(String appName, String siteId) =>
      PathInfo.parse('hyttahub/$appName/sites/$siteId/site_files');

  static const String _fileField = 'file';

  @override
  Future<void> uploadFile({
    required String appName,
    required String siteId,
    required String fileName,
    required String base64Data,
  }) async {
    final info = _filesPathInfo(appName, siteId);
    final bytes = base64Decode(base64Data);

    final existing = await _findRecord(info, fileName);
    if (existing != null) {
      await _client.collection(info.collection).delete(existing.id);
    }

    await _client.collection(info.collection).create(
          body: {
            'doc_id': fileName,
            ...info.fields,
          },
          files: [
            http.MultipartFile.fromBytes(_fileField, bytes, filename: fileName),
          ],
        );
  }

  @override
  Future<Uint8List> getFileBytes({
    required String appName,
    required String siteId,
    required String fileName,
  }) async {
    final url = await getFileUrl(
      appName: appName,
      siteId: siteId,
      fileName: fileName,
    );
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) return response.bodyBytes;
    throw Exception(
      'Failed to download file "$fileName": HTTP ${response.statusCode}',
    );
  }

  @override
  Future<String> getFileUrl({
    required String appName,
    required String siteId,
    required String fileName,
    int? expirationDays,
  }) async {
    final info = _filesPathInfo(appName, siteId);
    final record = await _findRecord(info, fileName);
    if (record == null) throw Exception('File not found: $fileName');

    final storedFiles = record.getListValue<String>(_fileField);
    if (storedFiles.isEmpty) {
      throw Exception('File field empty for record: $fileName');
    }
    final storedName = storedFiles.first;

    return _client.files.getUrl(record, storedName).toString();
  }

  @override
  Future<void> deleteFiles({
    required String appName,
    required String siteId,
    required List<String> fileNames,
  }) async {
    final info = _filesPathInfo(appName, siteId);
    for (final fileName in fileNames) {
      final record = await _findRecord(info, fileName);
      if (record != null) {
        await _client.collection(info.collection).delete(record.id);
      }
    }
  }

  @override
  Future<List<String>> listFiles(String prefix) async {
    final segments = prefix.split('/').where((s) => s.isNotEmpty).toList();
    final appName = segments.isNotEmpty ? segments.first : '';
    final siteId = segments.length > 1 ? segments[1] : '';
    
    final info = _filesPathInfo(appName, siteId);
    try {
      final records = await _client.collection(info.collection).getFullList(filter: info.filter);
      return records
          .map((r) => r.getStringValue('doc_id'))
          .where((id) => id.isNotEmpty)
          .toList();
    } on ClientException catch (e) {
      if (_isCollectionNotFound(e)) return [];
      rethrow;
    }
  }
}

/// A [HyttaHubBatch] implementation for PocketBase using PocketBase's
/// batch service (`createBatch()`).
class PocketbaseHyttaHubBatch implements HyttaHubBatch {
  PocketbaseHyttaHubBatch(this._storage);

  final PocketbaseHyttaHubStorage _storage;
  final List<Future<void> Function(BatchService pbBatch)> _operations = [];

  @override
  void setDocument(String path, String docId, Map<String, dynamic> data) {
    final info = PathInfo.parse(path);
    _operations.add((pbBatch) async {
      pbBatch.collection(info.collection).create(body: {
        'doc_id': docId,
        ...info.fields,
        ...data,
      });
    });
  }

  @override
  void updateDocument(String path, String docId, Map<String, dynamic> data) {
    final info = PathInfo.parse(path);
    _operations.add((pbBatch) async {
      final existing = await _storage._findRecord(info, docId);
      if (existing == null) {
        throw Exception('Document not found for updateDocument: $path/$docId');
      }
      pbBatch.collection(info.collection).update(existing.id, body: data);
    });
  }

  @override
  void commit() {
    // No-op: synchronous interface contract.
  }

  /// Executes all queued operations transactionally in a single HTTP batch request.
  Future<void> executeAll() async {
    if (_operations.isEmpty) return;
    final pbBatch = _storage._client.createBatch();
    for (final op in _operations) {
      await op(pbBatch);
    }
    _operations.clear();
    await pbBatch.send();
  }
}

/// One path in a batched probe: its flat table, the parent-ID field that
/// singles it out there, and its cursor.
class _ProbeTarget {
  _ProbeTarget(this.path, this.info, this.idField, this.id, this.cursor);

  final String path;
  final PathInfo info;
  final String idField;
  final String id;
  final int cursor;

  /// Paths that share a table, an app and an ID field go in one request.
  String get groupKey => '${info.collection}\u0000${info.app}\u0000$idField';

  /// Null for a path with no parent ID (read on its own).
  static _ProbeTarget? of(String path, int cursor) {
    final info = PathInfo.parse(path);
    final (String, String?) parent = info.siteId != null
        ? ('siteId', info.siteId)
        : info.accountId != null
        ? ('accountId', info.accountId)
        : ('serviceId', info.serviceId);
    final id = parent.$2;
    if (id == null) return null;
    return _ProbeTarget(path, info, parent.$1, id, cursor);
  }
}

class _StorageLifecycleObserver extends WidgetsBindingObserver {
  _StorageLifecycleObserver(this.onResume);
  final VoidCallback onResume;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      onResume();
    }
  }
}

/// Shared real-time listener state per [PocketBase] client instance.
///
/// Multiple [PocketbaseHyttaHubStorage] instances may wrap the same underlying
/// [PocketBase] client (and therefore share a single `RealtimeService` SSE
/// connection). Tracking active listeners per client ensures that
/// [forceReconnect] and automatic `SseClient` reconnects re-seed and
/// re-subscribe all active `listenCollection` and `listenEvents` streams.
///
/// Internal to this package — public only so the reconnect bookkeeping can be
/// unit tested without a live SSE connection.
@visibleForTesting
class ClientRealtimeState {
  ClientRealtimeState(this.client) {
    // One observer per client: an app resume reconnects once, however many
    // streams are open (it used to be one observer per stream, merged by
    // [forceReconnect]).
    try {
      WidgetsBinding.instance.addObserver(
        _StorageLifecycleObserver(() {
          if (activeListeners.isEmpty) return;
          if (kDebugMode) {
            print('[PB] App resumed, forcing full reconnect');
          }
          forceReconnect();
        }),
      );
    } catch (_) {
      // No WidgetsBinding (e.g. in unit tests): nothing to observe.
    }
    final prevOnDisconnect = client.realtime.onDisconnect;
    client.realtime.onDisconnect = (subscriptions) {
      prevOnDisconnect?.call(subscriptions);
      // If subscriptions is non-empty, the disconnect was caused by an
      // unexpected network/server error (not by unsubscribing all topics).
      // When SseClient auto-reconnects, refresh all active listeners so any
      // records created/updated during the disconnect gap are fetched.
      if (subscriptions.isNotEmpty && reconnectingFuture == null) {
        _scheduleRefreshAfterAutoReconnect();
      }
    };
  }

  /// Upper bound on how long [forceReconnect] waits for listeners to re-seed
  /// and re-subscribe. A listener parked in its retry loop (e.g. a collection
  /// that does not exist yet) must not pin [reconnectingFuture] forever and
  /// block every later reconnect and gap refresh.
  static const Duration _restartTimeout = Duration(seconds: 30);

  /// Delays between attempts to refresh listeners after the SDK's `SseClient`
  /// auto-reconnects. The first attempt usually lands while the connection is
  /// still coming back, so a single shot would silently give up on the very
  /// gap it exists to close.
  static const List<Duration> refreshBackoff = [
    Duration(seconds: 1),
    Duration(seconds: 3),
    Duration(seconds: 8),
    Duration(seconds: 20),
  ];

  final PocketBase client;
  final Set<Future<void> Function()> activeListeners = {};
  final Set<Future<bool> Function()> activeRefreshers = {};

  Future<void>? reconnectingFuture;
  Timer? _autoReconnectRefreshTimer;
  int _refreshAttempt = 0;

  void registerListener({
    required Future<void> Function() restart,
    required Future<bool> Function() refresh,
  }) {
    activeListeners.add(restart);
    activeRefreshers.add(refresh);
  }

  void unregisterListener({
    required Future<void> Function() restart,
    required Future<bool> Function() refresh,
  }) {
    activeListeners.remove(restart);
    activeRefreshers.remove(refresh);
  }

  void _scheduleRefreshAfterAutoReconnect({bool reset = true}) {
    if (reset) _refreshAttempt = 0;
    _autoReconnectRefreshTimer?.cancel();

    if (_refreshAttempt >= refreshBackoff.length) {
      if (kDebugMode) {
        print(
          '[PB] refresh after reconnect gave up after ${refreshBackoff.length} attempts',
        );
      }
      return;
    }

    _autoReconnectRefreshTimer = Timer(refreshBackoff[_refreshAttempt], () async {
      // A full reconnect supersedes the refresh — it re-seeds every listener.
      if (reconnectingFuture != null) return;

      final results = await Future.wait(
        List.of(activeRefreshers).map((refresh) async {
          // Treat a thrown refresher as a failed refresh. Without this the
          // rejection escapes into the Timer's zone, killing the retry chain.
          try {
            return await refresh();
          } catch (_) {
            return false;
          }
        }),
      );
      if (results.every((refreshed) => refreshed)) return;

      // At least one listener could not be refreshed (still offline, most
      // likely). Retry rather than leaving its gap unfilled.
      _refreshAttempt++;
      _scheduleRefreshAfterAutoReconnect(reset: false);
    });
  }

  Future<void> forceReconnect() {
    _autoReconnectRefreshTimer?.cancel();
    return reconnectingFuture ??= () async {
      if (kDebugMode) {
        print(
          '[PB] forceReconnect: tearing down SSE and restarting ${activeListeners.length} active listener(s)',
        );
      }
      try {
        await client.realtime.unsubscribe();
      } catch (_) {}

      // Wait for the restarts so [reconnectingFuture] spans the whole
      // reconnect rather than just the teardown. Otherwise a second
      // forceReconnect arriving mid-restart would call unsubscribe() again
      // and wipe subscriptions that are still being established.
      // Restart failures are already surfaced on the individual streams.
      try {
        await Future.wait(
          List.of(activeListeners).map((restart) => restart()),
        ).timeout(_restartTimeout);
      } catch (_) {}
    }().whenComplete(() {
      reconnectingFuture = null;
    });
  }
}
