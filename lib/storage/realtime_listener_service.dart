// Copyright (c) 2026 bjorge
//
// One realtime subscription per event log or collection, shared by every
// registrant. See OPTIMISTIC_REPLAY.md, Part 2, and REALTIME.md.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:hyttahub/collection_paths.dart';
import 'package:hyttahub/storage/base_hyttahub_storage.dart';

/// A registrant's handle on a shared event stream.
abstract class EventStreamRegistration {
  /// Stops delivery to this registrant. The last registrant on a path
  /// closes the underlying storage stream.
  Future<void> cancel();
}

/// A registrant's handle on a shared collection stream.
abstract class CollectionStreamRegistration {
  /// Stops delivery to this registrant. The last registrant on a path
  /// closes the underlying storage stream.
  Future<void> cancel();
}

/// Shares realtime event and collection streams between the registrants of
/// one storage.
///
/// Several blocs replay the same log: `SiteReplayBloc` and an app's replay
/// bloc both follow a site's `site_events`. Each used to open its own
/// [BaseHyttaHubStorage.listenEvents], so the backend carried one
/// subscription per bloc per path. Here there is one per path, fanned out
/// to every registrant.
///
/// - **Minimum cursor.** The shared stream seeds and re-seeds from the
///   lowest `lastVersion()` over its registrants, so nobody misses a
///   re-seed: `SiteReplayBloc` jumps holes while an app replay stalls at
///   them (REALTIME.md). Each registrant is handed only versions above its
///   own cursor.
/// - **Late joiners** get a one-shot read above their own cursor, without
///   disturbing the shared subscription: the stream seeded before they
///   arrived and will not seed again until a reconnect.
/// - [highestKnownVersion] is the highest version any registrant has
///   reached or the wire has carried, for writers that allocate versions.
///
/// Mutable collections ([registerCollectionStream]) are shared the same
/// way: one [BaseHyttaHubStorage.listenCollection] per path, its latest
/// snapshot cached for late registrants.
///
/// **Healthcheck.** For storages that report
/// [BaseHyttaHubStorage.needsLivenessProbe], one scheduler probes every open
/// log every `probeInterval` (the shortest any registrant asked for),
/// replacing the per-bloc resync timers. Each tick:
/// - skips logs that delivered anything within the last interval (the
///   quiet-period rule): an active log is evidently alive, and an event
///   still in SSE flight would otherwise look missed;
/// - reads the rest in one [BaseHyttaHubStorage.fetchEventsNewerThanBatch]
///   from each log's shared cursor, and dispatches whatever it finds at
///   once (duplicates are harmless);
/// - calls [BaseHyttaHubStorage.reconnectRealtime] at most once, and only on
///   evidence the transport is stale: a recovered event whose `t` is older
///   than [staleAge], or the same version recovered on two consecutive
///   ticks.
///
/// A collection stream is probed only if a registrant asked for it (a
/// `probeInterval`), and only when quiet, with one
/// [BaseHyttaHubStorage.probeCollection]. The count and newest `t` are
/// compared with the snapshot; drift counts as stale, and so reconnects
/// (which re-seeds the snapshot), when the newer `t` is older than
/// [staleAge] or the drift was already there on the previous tick. A
/// deletion has no `t`, so it takes the second tick.
///
/// One instance per storage object ([of]).
class RealtimeListenerService {
  RealtimeListenerService._(this.storage);

  final BaseHyttaHubStorage storage;

  static final Expando<RealtimeListenerService> _services =
      Expando<RealtimeListenerService>();

  /// The service for [storage], created on first use.
  static RealtimeListenerService of(BaseHyttaHubStorage storage) =>
      _services[storage] ??= RealtimeListenerService._(storage);

  final Map<String, _SharedEventStream> _eventStreams = {};
  final Map<String, _SharedCollectionStream> _collectionStreams = {};

  /// How old a recovered event must be (by its `t`) to count as missed
  /// rather than still in flight.
  static const Duration staleAge = Duration(seconds: 5);

  /// The clock the quiet period and [staleAge] are measured with.
  @visibleForTesting
  static DateTime Function() clock = DateTime.now;

  Timer? _probeTimer;
  Duration? _probeTimerInterval;
  bool _probing = false;

  /// Registers for the event log at [path].
  ///
  /// [lastVersion] is the registrant's own cursor, read on every seed, every
  /// re-seed and every delivery; like [BaseHyttaHubStorage.listenEvents],
  /// the service keeps no copy of it. [onEvents] receives only versions
  /// above it, possibly more than once (a re-seed overlaps live events),
  /// and must tolerate that.
  EventStreamRegistration registerEventStream(
    String path, {
    required String versionField,
    required String payloadField,
    required int Function() lastVersion,
    required void Function(Map<int, String> events) onEvents,
    void Function(Object error, StackTrace stackTrace)? onError,
    Duration? probeInterval,
  }) {
    final key = '$path\u0000$versionField\u0000$payloadField';
    final registrant = _EventRegistrant(
      lastVersion: lastVersion,
      onEvents: onEvents,
      onError: onError,
      probeInterval: probeInterval,
    );
    final existing = _eventStreams[key];
    if (existing != null) {
      existing.join(registrant);
    } else {
      final shared = _SharedEventStream(
        service: this,
        key: key,
        path: path,
        versionField: versionField,
        payloadField: payloadField,
        first: registrant,
      );
      _eventStreams[key] = shared;
      shared.start();
    }
    _scheduleProbe();
    return _EventStreamRegistration(this, key, registrant);
  }

  /// Registers for the mutable collection at [path].
  ///
  /// [onSnapshot] receives the whole collection, keyed by document id, on
  /// every change. A registrant joining an open path gets the cached
  /// snapshot straight away (in a microtask), rather than waiting for the
  /// next change. Each registrant gets its own copy of the outer map.
  ///
  /// [probeInterval] opts the collection into the healthcheck (see the
  /// class doc). Only ask for it where every write refreshes `t`.
  CollectionStreamRegistration registerCollectionStream(
    String path, {
    required void Function(Map<String, Map<String, dynamic>> snapshot)
    onSnapshot,
    void Function(Object error, StackTrace stackTrace)? onError,
    Duration? probeInterval,
  }) {
    final registrant = _CollectionRegistrant(
      onSnapshot: onSnapshot,
      onError: onError,
      probeInterval: probeInterval,
    );
    final existing = _collectionStreams[path];
    if (existing != null) {
      existing.join(registrant);
    } else {
      final shared = _SharedCollectionStream(
        service: this,
        path: path,
        first: registrant,
      );
      _collectionStreams[path] = shared;
      shared.start();
    }
    _scheduleProbe();
    return _CollectionStreamRegistration(this, path, registrant);
  }

  /// [registerCollectionStream] as a stream, for consumers built around
  /// one (`emit.onEach`, a widget's subscription). It registers on listen
  /// and cancels with the subscription; each listen is its own registrant.
  Stream<Map<String, Map<String, dynamic>>> watchCollection(
    String path, {
    Duration? probeInterval,
  }) {
    late StreamController<Map<String, Map<String, dynamic>>> controller;
    CollectionStreamRegistration? registration;
    controller = StreamController<Map<String, Map<String, dynamic>>>(
      onListen: () {
        registration = registerCollectionStream(
          path,
          onSnapshot: controller.add,
          onError: controller.addError,
          probeInterval: probeInterval,
        );
      },
      onCancel: () => registration?.cancel(),
    );
    return controller.stream;
  }

  /// The highest version known for [path]: the furthest any registrant has
  /// processed, or the highest the wire has carried. Null when nothing is
  /// registered on [path].
  int? highestKnownVersion(String path) {
    int? highest;
    for (final shared in _eventStreams.values) {
      if (shared.path != path) continue;
      final known = shared.highestKnownVersion;
      if (highest == null || known > highest) highest = known;
    }
    return highest;
  }

  /// Number of shared storage streams currently open (for tests and logs).
  @visibleForTesting
  int get openEventStreamCount => _eventStreams.length;

  /// Number of shared collection streams currently open.
  @visibleForTesting
  int get openCollectionStreamCount => _collectionStreams.length;

  Future<void> _unregisterCollection(
    String path,
    _CollectionRegistrant registrant,
  ) async {
    final shared = _collectionStreams[path];
    if (shared == null) return;
    final last = shared.leave(registrant);
    if (last) _collectionStreams.remove(path);
    _scheduleProbe();
    if (last) await shared.close();
  }

  Future<void> _unregister(String key, _EventRegistrant registrant) async {
    final shared = _eventStreams[key];
    if (shared == null) return;
    if (shared.leave(registrant)) {
      _eventStreams.remove(key);
      _scheduleProbe();
      await shared.close();
    } else {
      _scheduleProbe();
    }
  }

  // ── Healthcheck ─────────────────────────────────────────────────────────

  /// The shortest interval any registrant asked for; null for none.
  Duration? get _probeInterval {
    Duration? shortest;
    for (final shared in _eventStreams.values) {
      for (final r in shared._registrants) {
        final i = r.probeInterval;
        if (i != null && (shortest == null || i < shortest)) shortest = i;
      }
    }
    for (final shared in _collectionStreams.values) {
      final i = shared.probeInterval;
      if (i != null && (shortest == null || i < shortest)) shortest = i;
    }
    return shortest;
  }

  /// Arms, re-arms or drops the probe timer to match the registrations.
  /// A tick in flight re-arms when it finishes.
  void _scheduleProbe() {
    final interval = storage.needsLivenessProbe ? _probeInterval : null;
    if (interval == null) {
      _probeTimer?.cancel();
      _probeTimer = null;
      _probeTimerInterval = null;
      return;
    }
    if (_probing) return;
    if (_probeTimer != null && _probeTimerInterval == interval) return;
    _probeTimer?.cancel();
    _probeTimerInterval = interval;
    _probeTimer = Timer(interval, _onProbeTimer);
  }

  Future<void> _onProbeTimer() async {
    _probeTimer = null;
    _probeTimerInterval = null;
    _probing = true;
    try {
      await probeNow();
    } finally {
      _probing = false;
      _scheduleProbe();
    }
  }

  /// One healthcheck tick (the timer calls it; tests may too).
  @visibleForTesting
  Future<void> probeNow() async {
    final interval = _probeInterval;
    if (interval == null || !storage.needsLivenessProbe) return;
    final now = clock();

    // Quiet logs only, grouped by field names (one batched read each).
    final groups = <String, List<_SharedEventStream>>{};
    for (final shared in _eventStreams.values) {
      if (now.difference(shared.lastActivity) < interval) continue;
      groups
          .putIfAbsent(
            '${shared.versionField}\u0000${shared.payloadField}',
            () => [],
          )
          .add(shared);
    }

    var reconnect = false;
    final collectionChecks = <Future<bool>>[
      for (final shared in _collectionStreams.values)
        if (shared.probeInterval != null &&
            now.difference(shared.lastActivity) >= interval)
          shared.probe(now),
    ];

    for (final streams in groups.values) {
      final cursors = <String, int>{};
      final byPath = <String, List<_SharedEventStream>>{};
      for (final shared in streams) {
        final cursor = shared._minCursor();
        final existing = cursors[shared.path];
        if (existing == null || cursor < existing) {
          cursors[shared.path] = cursor;
        }
        byPath.putIfAbsent(shared.path, () => []).add(shared);
      }
      final Map<String, List<Map<String, dynamic>>> found;
      try {
        found = await storage.fetchEventsNewerThanBatch(
          cursors,
          versionField: streams.first.versionField,
        );
      } catch (e) {
        if (kDebugMode) print('[Realtime] probe failed: $e');
        continue;
      }
      for (final entry in found.entries) {
        for (final shared in byPath[entry.key] ?? const []) {
          if (shared.recover(entry.value, now)) reconnect = true;
        }
      }
    }
    for (final stale in await Future.wait(collectionChecks)) {
      if (stale) reconnect = true;
    }

    if (reconnect) {
      if (kDebugMode) {
        print('[Realtime] probe found the transport stale: reconnecting');
      }
      try {
        await storage.reconnectRealtime();
      } catch (e) {
        if (kDebugMode) print('[Realtime] reconnect failed: $e');
      }
    }
  }
}

class _EventRegistrant {
  _EventRegistrant({
    required this.lastVersion,
    required this.onEvents,
    required this.onError,
    required this.probeInterval,
  });

  final int Function() lastVersion;
  final Duration? probeInterval;
  final void Function(Map<int, String> events) onEvents;
  final void Function(Object error, StackTrace stackTrace)? onError;

  /// Hands over the versions above this registrant's cursor, if any.
  void deliver(Map<int, String> events) {
    final cursor = lastVersion();
    final fresh = <int, String>{
      for (final e in events.entries)
        if (e.key > cursor) e.key: e.value,
    };
    if (fresh.isNotEmpty) onEvents(fresh);
  }
}

class _EventStreamRegistration implements EventStreamRegistration {
  _EventStreamRegistration(this._service, this._key, this._registrant);

  final RealtimeListenerService _service;
  final String _key;
  final _EventRegistrant _registrant;
  bool _cancelled = false;

  @override
  Future<void> cancel() async {
    if (_cancelled) return;
    _cancelled = true;
    await _service._unregister(_key, _registrant);
  }
}

class _SharedEventStream {
  _SharedEventStream({
    required this.service,
    required this.key,
    required this.path,
    required this.versionField,
    required this.payloadField,
    required _EventRegistrant first,
  }) {
    _registrants.add(first);
  }

  final RealtimeListenerService service;
  final String key;
  final String path;
  final String versionField;
  final String payloadField;

  final List<_EventRegistrant> _registrants = [];
  StreamSubscription<Map<int, String>>? _subscription;
  int _highestSeen = 0;
  bool _closed = false;

  /// When this log last delivered anything (or started): the quiet period
  /// is measured from here.
  DateTime lastActivity = RealtimeListenerService.clock();

  /// Versions the previous probe recovered: seeing one again means the
  /// registrants could not take it, or the transport keeps missing it.
  Set<int> _lastRecovered = const {};

  int get highestKnownVersion {
    var highest = _highestSeen;
    for (final r in _registrants) {
      final v = r.lastVersion();
      if (v > highest) highest = v;
    }
    return highest;
  }

  /// The lowest cursor over the registrants: what a (re-)seed must cover.
  int _minCursor() {
    if (_registrants.isEmpty) return _highestSeen;
    var lowest = _registrants.first.lastVersion();
    for (final r in _registrants.skip(1)) {
      final v = r.lastVersion();
      if (v < lowest) lowest = v;
    }
    return lowest;
  }

  void start() {
    _subscription = service.storage
        .listenEvents(
          path,
          lastVersion: _minCursor,
          versionField: versionField,
          payloadField: payloadField,
        )
        .listen(_dispatch, onError: _dispatchError);
  }

  void _dispatch(Map<int, String> events) {
    if (_closed || events.isEmpty) return;
    lastActivity = RealtimeListenerService.clock();
    for (final v in events.keys) {
      if (v > _highestSeen) _highestSeen = v;
    }
    // A registrant may cancel from inside its handler.
    for (final r in List.of(_registrants)) {
      if (_registrants.contains(r)) r.deliver(events);
    }
  }

  void _dispatchError(Object error, StackTrace stackTrace) {
    if (_closed) return;
    for (final r in List.of(_registrants)) {
      r.onError?.call(error, stackTrace);
    }
  }

  /// Adds a registrant to a stream that has already seeded, and seeds it
  /// on its own. It is added first, so anything arriving live while the
  /// read is in flight reaches it too (the overlap is de-duplicated by the
  /// registrant's cursor, as with a re-seed).
  void join(_EventRegistrant registrant) {
    _registrants.add(registrant);
    unawaited(_seedLateJoiner(registrant));
  }

  Future<void> _seedLateJoiner(_EventRegistrant registrant) async {
    final floor = registrant.lastVersion();
    try {
      final docs = await service.storage.getCollection(
        path,
        newerThan: VersionFilter(field: versionField, version: floor),
      );
      if (_closed || !_registrants.contains(registrant)) return;
      final events = <int, String>{};
      for (final doc in docs) {
        final rawVersion = doc[versionField];
        final payload = doc[payloadField];
        if (rawVersion is! num || payload is! String) continue;
        final v = rawVersion.toInt();
        // Re-checked: a backend may not narrow the read.
        if (v > floor) events[v] = payload;
      }
      if (kDebugMode) {
        print(
          '[Realtime] late joiner on $path seeded above v$floor: '
          '${events.keys.toList()..sort()}',
        );
      }
      for (final v in events.keys) {
        if (v > _highestSeen) _highestSeen = v;
      }
      registrant.deliver(events);
    } catch (e, st) {
      // The registrant's own recovery (gap timer, resync) covers a missed
      // seed; surface the error the way a failed stream would.
      if (_closed || !_registrants.contains(registrant)) return;
      registrant.onError?.call(e, st);
    }
  }

  /// Hands a probe's findings to the registrants. True when they show the
  /// transport is stale (see [RealtimeListenerService]).
  bool recover(List<Map<String, dynamic>> docs, DateTime now) {
    if (_closed) return false;
    final cursor = _minCursor();
    final events = <int, String>{};
    var stale = false;
    for (final doc in docs) {
      final rawVersion = doc[versionField];
      final payload = doc[payloadField];
      if (rawVersion is! num || payload is! String) continue;
      final v = rawVersion.toInt();
      if (v <= cursor) continue;
      events[v] = payload;
      final t = _timestampOf(doc);
      if (t != null && now.difference(t) > RealtimeListenerService.staleAge) {
        stale = true;
      }
    }
    if (events.keys.any(_lastRecovered.contains)) stale = true;
    _lastRecovered = events.keys.toSet();
    if (events.isEmpty) return false;
    if (kDebugMode) {
      print(
        '[Realtime] probe recovered ${events.keys.toList()..sort()} on '
        '$path above v$cursor${stale ? ' (stale)' : ''}',
      );
    }
    _dispatch(events);
    return stale;
  }

  /// The document's timestamp (`t`), if it is a parsable time. Firestore timestamps
  /// never get here: Firestore is not probed.
  static DateTime? _timestampOf(Map<String, dynamic> doc) {
    final t = doc[docTimeStamp];
    if (t is DateTime) return t;
    if (t is String) return DateTime.tryParse(t);
    return null;
  }

  /// Removes [registrant]; true when it was the last one.
  bool leave(_EventRegistrant registrant) {
    _registrants.remove(registrant);
    return _registrants.isEmpty;
  }

  Future<void> close() async {
    _closed = true;
    await _subscription?.cancel();
    _subscription = null;
  }
}

class _CollectionRegistrant {
  _CollectionRegistrant({
    required this.onSnapshot,
    required this.onError,
    required this.probeInterval,
  });

  final void Function(Map<String, Map<String, dynamic>> snapshot) onSnapshot;
  final void Function(Object error, StackTrace stackTrace)? onError;
  final Duration? probeInterval;
}

class _CollectionStreamRegistration implements CollectionStreamRegistration {
  _CollectionStreamRegistration(this._service, this._path, this._registrant);

  final RealtimeListenerService _service;
  final String _path;
  final _CollectionRegistrant _registrant;
  bool _cancelled = false;

  @override
  Future<void> cancel() async {
    if (_cancelled) return;
    _cancelled = true;
    await _service._unregisterCollection(_path, _registrant);
  }
}

class _SharedCollectionStream {
  _SharedCollectionStream({
    required this.service,
    required this.path,
    required _CollectionRegistrant first,
  }) {
    _registrants.add(first);
  }

  final RealtimeListenerService service;
  final String path;

  final List<_CollectionRegistrant> _registrants = [];
  StreamSubscription<Map<String, Map<String, dynamic>>>? _subscription;
  Map<String, Map<String, dynamic>>? _snapshot;
  bool _closed = false;

  /// When the collection last delivered a snapshot (or started).
  DateTime lastActivity = RealtimeListenerService.clock();

  /// Watermarks of the current snapshot, for the probe.
  int _knownCount = 0;
  DateTime? _maxTimestamp;

  /// Whether the previous probe saw drift.
  bool _drifted = false;

  /// The shortest interval a registrant of this path asked for; null when
  /// none wants it probed.
  Duration? get probeInterval {
    Duration? shortest;
    for (final r in _registrants) {
      final i = r.probeInterval;
      if (i != null && (shortest == null || i < shortest)) shortest = i;
    }
    return shortest;
  }

  void start() {
    _subscription = service.storage
        .listenCollection(path)
        .listen(_dispatch, onError: _dispatchError);
  }

  void _dispatch(Map<String, Map<String, dynamic>> snapshot) {
    if (_closed) return;
    _snapshot = snapshot;
    lastActivity = RealtimeListenerService.clock();
    _knownCount = snapshot.length;
    _maxTimestamp = null;
    for (final doc in snapshot.values) {
      final t = _SharedEventStream._timestampOf(doc);
      if (t != null && (_maxTimestamp == null || t.isAfter(_maxTimestamp!))) {
        _maxTimestamp = t;
      }
    }
    _drifted = false;
    for (final r in List.of(_registrants)) {
      if (_registrants.contains(r)) r.onSnapshot(Map.of(snapshot));
    }
  }

  void _dispatchError(Object error, StackTrace stackTrace) {
    if (_closed) return;
    for (final r in List.of(_registrants)) {
      r.onError?.call(error, stackTrace);
    }
  }

  /// Adds a registrant, handing it the cached snapshot if there is one.
  void join(_CollectionRegistrant registrant) {
    _registrants.add(registrant);
    if (_snapshot == null) return;
    scheduleMicrotask(() {
      final snapshot = _snapshot;
      if (_closed || snapshot == null || !_registrants.contains(registrant)) {
        return;
      }
      registrant.onSnapshot(Map.of(snapshot));
    });
  }

  /// One healthcheck read. True when the drift shows the transport is
  /// stale (see [RealtimeListenerService]).
  Future<bool> probe(DateTime now) async {
    // Nothing to compare against until the first snapshot.
    if (_snapshot == null) return false;
    final CollectionProbeResult? result;
    try {
      result = await service.storage.probeCollection(path);
    } catch (e) {
      if (kDebugMode) print('[Realtime] collection probe failed on $path: $e');
      return false;
    }
    if (result == null || _closed) return false;
    final latest = result.latest;
    final newer = latest != null &&
        (_maxTimestamp == null || latest.isAfter(_maxTimestamp!));
    final drift = newer || result.count != _knownCount;
    if (!drift) {
      _drifted = false;
      return false;
    }
    final stale = _drifted ||
        (newer && now.difference(latest) > RealtimeListenerService.staleAge);
    _drifted = true;
    if (kDebugMode) {
      print(
        '[Realtime] collection probe drift on $path: count '
        '${result.count} vs $_knownCount, newest $latest vs $_maxTimestamp'
        '${stale ? ' (stale)' : ''}',
      );
    }
    return stale;
  }

  /// Removes [registrant]; true when it was the last one.
  bool leave(_CollectionRegistrant registrant) {
    _registrants.remove(registrant);
    return _registrants.isEmpty;
  }

  Future<void> close() async {
    _closed = true;
    await _subscription?.cancel();
    _subscription = null;
  }
}
