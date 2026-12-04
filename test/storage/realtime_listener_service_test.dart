// RealtimeListenerService: one storage stream per event log, fanned out.

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hyttahub/collection_paths.dart';
import 'package:hyttahub/storage/in_memory_hyttahub_storage.dart';
import 'package:hyttahub/storage/realtime_listener_service.dart';

/// Counts the storage streams opened and keeps the cursor each was given.
class _SpyStorage extends InMemoryHyttaHubStorage {
  int listens = 0;
  int Function()? lastCursor;
  int reads = 0;

  @override
  Stream<Map<int, String>> listenEvents(
    String path, {
    required int Function() lastVersion,
    required String versionField,
    required String payloadField,
  }) {
    listens++;
    lastCursor = lastVersion;
    return super.listenEvents(
      path,
      lastVersion: lastVersion,
      versionField: versionField,
      payloadField: payloadField,
    );
  }

  @override
  Future<List<Map<String, dynamic>>> getCollection(
    String path, {
    String? orderBy,
    bool descending = false,
    int? limit,
    List<String>? fields,
    newerThan,
  }) {
    reads++;
    return super.getCollection(
      path,
      orderBy: orderBy,
      descending: descending,
      limit: limit,
      fields: fields,
      newerThan: newerThan,
    );
  }

  Future<void> put(String path, int v) => setDocument(path, '$v', {
    docVersion: v,
    docPayload: 'e$v',
  });
}

/// A registrant that processes everything it is given, like a replay bloc.
class _Follower {
  _Follower(this.service, this.path, {this.cursor = 0});

  final RealtimeListenerService service;
  final String path;
  int cursor;
  final List<Map<int, String>> batches = [];
  late final EventStreamRegistration registration;

  _Follower start() {
    registration = service.registerEventStream(
      path,
      versionField: docVersion,
      payloadField: docPayload,
      lastVersion: () => cursor,
      onEvents: (events) {
        batches.add(events);
        for (final v in events.keys) {
          if (v > cursor) cursor = v;
        }
      },
    );
    return this;
  }

  List<int> get versions => [
    for (final b in batches) ...b.keys,
  ]..sort();
}

void main() {
  const pathA = 'hyttahub/test/sites/a/site_events';
  const pathB = 'hyttahub/test/sites/b/site_events';

  late _SpyStorage storage;
  late RealtimeListenerService service;

  setUp(() {
    storage = _SpyStorage();
    service = RealtimeListenerService.of(storage);
  });

  test('one storage stream per path, fanned out to every registrant', () async {
    await storage.put(pathA, 1);
    final a = _Follower(service, pathA).start();
    final b = _Follower(service, pathA).start();
    await pumpEventQueue();

    expect(storage.listens, 1);
    expect(service.openEventStreamCount, 1);
    expect(a.versions, [1]);
    expect(b.versions, [1]);

    await storage.put(pathA, 2);
    await pumpEventQueue();
    expect(a.versions, [1, 2]);
    expect(b.versions, [1, 2]);

    await a.registration.cancel();
    await b.registration.cancel();
  });

  test('the same service is returned for the same storage', () {
    expect(RealtimeListenerService.of(storage), same(service));
    expect(RealtimeListenerService.of(_SpyStorage()), isNot(same(service)));
  });

  test('the shared cursor is the lowest registrant cursor', () async {
    final ahead = _Follower(service, pathA, cursor: 7).start();
    final behind = _Follower(service, pathA, cursor: 3).start();
    await pumpEventQueue();
    expect(storage.lastCursor!(), 3);

    behind.cursor = 9;
    expect(storage.lastCursor!(), 7);

    await ahead.registration.cancel();
    await behind.registration.cancel();
  });

  test('each registrant gets only versions above its own cursor', () async {
    for (var v = 1; v <= 3; v++) {
      await storage.put(pathA, v);
    }
    final fresh = _Follower(service, pathA).start();
    await pumpEventQueue();
    final ahead = _Follower(service, pathA, cursor: 2).start();
    await pumpEventQueue();

    await storage.put(pathA, 4);
    await pumpEventQueue();
    expect(fresh.versions, [1, 2, 3, 4]);
    expect(ahead.versions, [3, 4]);

    await fresh.registration.cancel();
    await ahead.registration.cancel();
  });

  test('a late joiner is seeded on its own', () async {
    for (var v = 1; v <= 3; v++) {
      await storage.put(pathA, v);
    }
    final first = _Follower(service, pathA).start();
    await pumpEventQueue();
    expect(first.versions, [1, 2, 3]);
    final readsBefore = storage.reads;

    final late = _Follower(service, pathA).start();
    await pumpEventQueue();
    expect(late.versions, [1, 2, 3]);
    expect(storage.reads, readsBefore + 1, reason: 'one read, for the joiner');
    expect(storage.listens, 1, reason: 'no second subscription');
    expect(first.batches.length, 1, reason: 'the first registrant is untouched');

    await first.registration.cancel();
    await late.registration.cancel();
  });

  test('the last cancel closes the storage stream', () async {
    final a = _Follower(service, pathA).start();
    final b = _Follower(service, pathA).start();
    await pumpEventQueue();

    await a.registration.cancel();
    expect(service.openEventStreamCount, 1);
    await b.registration.cancel();
    expect(service.openEventStreamCount, 0);

    // Cancelled registrants hear nothing more.
    await storage.put(pathA, 1);
    await pumpEventQueue();
    expect(a.versions, isEmpty);

    // A new registrant opens a fresh stream.
    final c = _Follower(service, pathA).start();
    await pumpEventQueue();
    expect(storage.listens, 2);
    expect(c.versions, [1]);
    await c.registration.cancel();
  });

  test('cancel is idempotent', () async {
    final a = _Follower(service, pathA).start();
    final b = _Follower(service, pathA).start();
    await a.registration.cancel();
    await a.registration.cancel();
    expect(service.openEventStreamCount, 1, reason: 'b is still registered');
    await b.registration.cancel();
  });

  test('paths are independent', () async {
    final a = _Follower(service, pathA).start();
    final b = _Follower(service, pathB).start();
    await pumpEventQueue();
    await storage.put(pathB, 1);
    await pumpEventQueue();

    expect(storage.listens, 2);
    expect(a.versions, isEmpty);
    expect(b.versions, [1]);

    await a.registration.cancel();
    await b.registration.cancel();
  });

  test('highestKnownVersion: registrant cursors and the wire', () async {
    expect(service.highestKnownVersion(pathA), isNull);

    final behind = _Follower(service, pathA, cursor: 0).start();
    final ahead = _Follower(service, pathA, cursor: 5).start();
    await pumpEventQueue();
    expect(service.highestKnownVersion(pathA), 5);

    await storage.put(pathA, 6);
    await pumpEventQueue();
    // Seen on the wire, even by a registrant still behind.
    behind.cursor = 0;
    ahead.cursor = 0;
    expect(service.highestKnownVersion(pathA), 6);

    await behind.registration.cancel();
    await ahead.registration.cancel();
    expect(service.highestKnownVersion(pathA), isNull);
  });

  test('a registrant can cancel from inside its handler', () async {
    late EventStreamRegistration self;
    final seen = <int>[];
    self = service.registerEventStream(
      pathA,
      versionField: docVersion,
      payloadField: docPayload,
      lastVersion: () => seen.isEmpty ? 0 : seen.last,
      onEvents: (events) {
        seen.addAll(events.keys);
        unawaited(self.cancel());
      },
    );
    final other = _Follower(service, pathA).start();
    await pumpEventQueue();
    await storage.put(pathA, 1);
    await pumpEventQueue();
    await storage.put(pathA, 2);
    await pumpEventQueue();

    expect(seen, [1]);
    expect(other.versions, [1, 2]);
    await other.registration.cancel();
  });
}
