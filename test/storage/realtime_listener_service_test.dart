// RealtimeListenerService: one storage stream per event log, fanned out.

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hyttahub/collection_paths.dart';
import 'package:hyttahub/common_blocs/event_writer.dart';
import 'package:hyttahub/storage/base_hyttahub_storage.dart';
import 'package:hyttahub/storage/in_memory_hyttahub_storage.dart';
import 'package:hyttahub/storage/realtime_listener_service.dart';

/// Counts the storage streams opened and keeps the cursor each was given.
class _SpyStorage extends InMemoryHyttaHubStorage {
  int listens = 0;
  int Function()? lastCursor;
  int reads = 0;
  int collectionListens = 0;

  @override
  Stream<Map<String, Map<String, dynamic>>> listenCollection(String path) {
    collectionListens++;
    return super.listenCollection(path);
  }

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

/// Asks for the healthcheck, and records its batched reads and reconnects.
class _ProbedStorage extends _SpyStorage {
  final List<Map<String, int>> probes = [];
  int reconnects = 0;

  @override
  bool get needsLivenessProbe => true;

  @override
  Future<Map<String, List<Map<String, dynamic>>>> fetchEventsNewerThanBatch(
    Map<String, int> cursors, {
    required String versionField,
  }) {
    probes.add(Map.of(cursors));
    return super.fetchEventsNewerThanBatch(cursors, versionField: versionField);
  }

  @override
  Future<void> reconnectRealtime() async => reconnects++;

  int collectionProbes = 0;

  /// What a metadata `GET` would see: the stored count and newest `t`.
  @override
  Future<CollectionProbeResult?> probeCollection(String path) async {
    collectionProbes++;
    final docs = data[path]?.values ?? const <Map<String, dynamic>>[];
    DateTime? latest;
    for (final doc in docs) {
      final t = DateTime.tryParse('${doc[docTimeStamp]}');
      if (t != null && (latest == null || t.isAfter(latest))) latest = t;
    }
    return CollectionProbeResult(count: docs.length, latest: latest);
  }

  /// Writes a document without notifying listeners: a missed SSE update.
  void slipDoc(String path, String id, DateTime t) {
    data.putIfAbsent(path, () => {})[id] = {
      docTimeStamp: t.toIso8601String(),
    };
  }

  /// Writes an event without notifying listeners: a missed SSE message.
  void slip(String path, int v, DateTime t) {
    data.putIfAbsent(path, () => {})['$v'] = {
      docVersion: v,
      docPayload: 'e$v',
      docTimeStamp: t.toIso8601String(),
    };
  }
}

/// A registrant that processes everything it is given, like a replay bloc.
class _Follower {
  _Follower(this.service, this.path, {this.cursor = 0, this.probeInterval});

  final RealtimeListenerService service;
  final String path;
  final Duration? probeInterval;
  int cursor;

  /// While true, deliveries are recorded but the cursor stays put (a
  /// replay stalled at a hole).
  bool stalled = false;
  final List<Map<int, String>> batches = [];
  late final EventStreamRegistration registration;

  _Follower start() {
    registration = service.registerEventStream(
      path,
      versionField: docVersion,
      payloadField: docPayload,
      lastVersion: () => cursor,
      probeInterval: probeInterval,
      onEvents: (events) {
        batches.add(events);
        if (stalled) return;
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

  group('healthcheck', () {
    const interval = Duration(seconds: 13);
    late _ProbedStorage probed;
    late RealtimeListenerService svc;
    late DateTime now;

    setUp(() {
      probed = _ProbedStorage();
      svc = RealtimeListenerService.of(probed);
      now = DateTime(2026, 12, 3, 12);
      RealtimeListenerService.clock = () => now;
    });

    tearDown(() {
      RealtimeListenerService.clock = DateTime.now;
    });

    Future<_Follower> follow(String path) async {
      final f = _Follower(svc, path, probeInterval: interval).start();
      await pumpEventQueue();
      return f;
    }

    test('a missed old event is recovered and the transport reconnected',
        () async {
      final f = await follow(pathA);
      now = now.add(interval);
      probed.slip(pathA, 1, now.subtract(const Duration(seconds: 30)));

      await svc.probeNow();
      await pumpEventQueue();
      expect(probed.probes, [
        {pathA: 0},
      ]);
      expect(f.versions, [1]);
      expect(probed.reconnects, 1);
      await f.registration.cancel();
    });

    test('a fresh event is dispatched without a reconnect', () async {
      final f = await follow(pathA);
      now = now.add(interval);
      probed.slip(pathA, 1, now.subtract(const Duration(seconds: 1)));

      await svc.probeNow();
      expect(f.versions, [1]);
      expect(probed.reconnects, 0, reason: 'probably still in SSE flight');
      await f.registration.cancel();
    });

    test('the same version recovered twice reconnects', () async {
      final f = await follow(pathA);
      f.stalled = true;
      now = now.add(interval);
      probed.slip(pathA, 1, now);

      await svc.probeNow();
      expect(probed.reconnects, 0);
      now = now.add(interval);
      await svc.probeNow();
      expect(probed.reconnects, 1);
      await f.registration.cancel();
    });

    test('a log active within the interval is not probed', () async {
      final f = await follow(pathA);
      now = now.add(interval - const Duration(seconds: 1));
      await svc.probeNow();
      expect(probed.probes, isEmpty, reason: 'just started: still quiet');

      now = now.add(const Duration(seconds: 2));
      await probed.put(pathA, 1); // live delivery restarts the quiet period
      await pumpEventQueue();
      await svc.probeNow();
      expect(probed.probes, isEmpty);

      now = now.add(interval);
      await svc.probeNow();
      expect(probed.probes, [
        {pathA: 1},
      ]);
      await f.registration.cancel();
    });

    test('quiet logs are read in one batch, from their shared cursor',
        () async {
      final a1 = await follow(pathA);
      final a2 = _Follower(svc, pathA, cursor: 4, probeInterval: interval)
          .start();
      final b = await follow(pathB);
      await probed.put(pathB, 1);
      await pumpEventQueue();
      now = now.add(interval * 2);

      await svc.probeNow();
      expect(probed.probes, [
        {pathA: 0, pathB: 1},
      ]);
      expect(probed.reconnects, 0, reason: 'nothing was missing');
      for (final f in [a1, a2, b]) {
        await f.registration.cancel();
      }
    });

    test('the timer runs at the shortest interval and stops with the last '
        'registrant', () async {
      RealtimeListenerService.clock = DateTime.now;
      final f = _Follower(
        svc,
        pathA,
        probeInterval: const Duration(milliseconds: 40),
      ).start();
      await Future<void>.delayed(const Duration(milliseconds: 150));
      expect(probed.probes, isNotEmpty);

      await f.registration.cancel();
      final count = probed.probes.length;
      await Future<void>.delayed(const Duration(milliseconds: 120));
      expect(probed.probes.length, count);
    });

    test('no probe without an interval, or on a storage that needs none',
        () async {
      final noInterval = _Follower(svc, pathA).start();
      now = now.add(interval);
      await svc.probeNow();
      expect(probed.probes, isEmpty);
      await noInterval.registration.cancel();

      final plain = _SpyStorage(); // in-memory: needsLivenessProbe false
      final plainSvc = RealtimeListenerService.of(plain);
      final f = _Follower(plainSvc, pathA, probeInterval: interval).start();
      await plainSvc.probeNow();
      expect(plain.reads, 0);
      await f.registration.cancel();
    });
  });

  group('collection streams', () {
    const usersPath = 'hyttahub/app/sites/s1/site_users';
    late _SpyStorage storage;
    late RealtimeListenerService svc;

    setUp(() {
      storage = _SpyStorage();
      svc = RealtimeListenerService.of(storage);
    });

    Future<void> putUser(String email, int id) =>
        storage.setDocument(usersPath, email, {docUserId: id});

    test('registrants share one storage stream and both get updates',
        () async {
      await putUser('a@x', 1);
      final a = <Map<String, Map<String, dynamic>>>[];
      final b = <Map<String, Map<String, dynamic>>>[];
      final ra = svc.registerCollectionStream(usersPath, onSnapshot: a.add);
      await pumpEventQueue();
      final rb = svc.registerCollectionStream(usersPath, onSnapshot: b.add);
      await pumpEventQueue();

      expect(storage.collectionListens, 1);
      expect(svc.openCollectionStreamCount, 1);
      expect(a.single.keys, ['a@x']);
      expect(b.single.keys, ['a@x'], reason: 'late joiner gets the cache');

      await putUser('b@x', 2);
      await pumpEventQueue();
      expect(a.last.keys, unorderedEquals(['a@x', 'b@x']));
      expect(b.last.keys, unorderedEquals(['a@x', 'b@x']));

      await ra.cancel();
      expect(svc.openCollectionStreamCount, 1);
      await rb.cancel();
      expect(svc.openCollectionStreamCount, 0);
    });

    test('each registrant gets its own copy of the snapshot', () async {
      await putUser('a@x', 1);
      final a = <Map<String, Map<String, dynamic>>>[];
      final b = <Map<String, Map<String, dynamic>>>[];
      final ra = svc.registerCollectionStream(usersPath, onSnapshot: a.add);
      final rb = svc.registerCollectionStream(usersPath, onSnapshot: b.add);
      await pumpEventQueue();
      a.last.remove('a@x');
      expect(b.last.keys, ['a@x']);
      await ra.cancel();
      await rb.cancel();
    });

    test('watchCollection registers on listen and cancels with it', () async {
      await putUser('a@x', 1);
      final seen = <Map<String, Map<String, dynamic>>>[];
      final stream = svc.watchCollection(usersPath);
      expect(svc.openCollectionStreamCount, 0, reason: 'lazy until listened');

      final sub = stream.listen(seen.add);
      await pumpEventQueue();
      expect(svc.openCollectionStreamCount, 1);
      expect(seen.single.keys, ['a@x']);

      await sub.cancel();
      expect(svc.openCollectionStreamCount, 0);
    });
  });

  group('collection healthcheck', () {
    const statesPath = 'hyttahub/app/game_states';
    const interval = Duration(seconds: 13);
    late _ProbedStorage probed;
    late RealtimeListenerService svc;
    late DateTime now;

    setUp(() {
      probed = _ProbedStorage();
      svc = RealtimeListenerService.of(probed);
      now = DateTime.utc(2026, 12, 3, 12);
      RealtimeListenerService.clock = () => now;
    });

    tearDown(() {
      RealtimeListenerService.clock = DateTime.now;
    });

    Future<CollectionStreamRegistration> watch({bool probe = true}) async {
      probed.slipDoc(statesPath, 'g1', now);
      final r = svc.registerCollectionStream(
        statesPath,
        onSnapshot: (_) {},
        probeInterval: probe ? interval : null,
      );
      await pumpEventQueue();
      return r;
    }

    test('a collection nobody asked to probe is not probed', () async {
      final r = await watch(probe: false);
      now = now.add(interval);
      await svc.probeNow();
      expect(probed.collectionProbes, 0);
      await r.cancel();
    });

    test('in sync: probed, no reconnect', () async {
      final r = await watch();
      now = now.add(interval);
      await svc.probeNow();
      expect(probed.collectionProbes, 1);
      expect(probed.reconnects, 0);
      await r.cancel();
    });

    test('an active collection is not probed', () async {
      final r = await watch();
      now = now.add(interval - const Duration(seconds: 1));
      await svc.probeNow();
      expect(probed.collectionProbes, 0);
      await r.cancel();
    });

    test('a missed old update reconnects on the first tick', () async {
      final r = await watch();
      now = now.add(interval);
      probed.slipDoc(statesPath, 'g2', now.subtract(const Duration(seconds: 9)));
      await svc.probeNow();
      expect(probed.reconnects, 1);
      await r.cancel();
    });

    test('a fresh update waits a tick before reconnecting', () async {
      final r = await watch();
      now = now.add(interval);
      probed.slipDoc(statesPath, 'g2', now);
      await svc.probeNow();
      expect(probed.reconnects, 0, reason: 'probably still in flight');
      now = now.add(interval);
      await svc.probeNow();
      expect(probed.reconnects, 1);
      await r.cancel();
    });

    test('a missed deletion reconnects on the second tick', () async {
      final r = await watch();
      probed.data[statesPath]!.remove('g1');
      now = now.add(interval);
      await svc.probeNow();
      expect(probed.reconnects, 0);
      now = now.add(interval);
      await svc.probeNow();
      expect(probed.reconnects, 1);
      await r.cancel();
    });

    test('a delivered snapshot clears the drift', () async {
      final r = await watch();
      now = now.add(interval);
      probed.slipDoc(statesPath, 'g2', now);
      await svc.probeNow();
      // The update arrives after all.
      await probed.setDocument(statesPath, 'g2', {
        docTimeStamp: now.toIso8601String(),
      });
      await pumpEventQueue();
      now = now.add(interval);
      await svc.probeNow();
      expect(probed.reconnects, 0);
      await r.cancel();
    });
  });

  test('StorageEventWriter reports the service\'s highest known version',
      () async {
    final storage = _SpyStorage();
    final writer = StorageEventWriter(storage: storage);
    final path = collectionSiteEventsPath('s9');
    expect(writer.highestKnownVersion(siteId: 's9'), 0, reason: 'no listener');

    final f = _Follower(RealtimeListenerService.of(storage), path)..stalled = true;
    f.start();
    await pumpEventQueue();
    await storage.put(path, 1);
    await storage.put(path, 2);
    await pumpEventQueue();
    expect(f.cursor, 0, reason: 'the replay has not taken them');
    expect(writer.highestKnownVersion(siteId: 's9'), 2);
    await f.registration.cancel();
  });
}
