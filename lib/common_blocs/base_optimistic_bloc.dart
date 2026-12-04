// Copyright (c) 2026 bjorge

import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:hyttahub/common_blocs/event_writer.dart';
import 'package:hyttahub/common_blocs/optimistic_adapter.dart';
import 'package:hyttahub/hyttahub_options.dart';
import 'package:hyttahub/proto/allowed_emails_bloc.pb.dart';
import 'package:hyttahub/proto/auth_bloc.pb.dart';
import 'package:hyttahub/proto/common_blocs.pb.dart';
import 'package:hyttahub/proto/optimistic_replay.pb.dart';
import 'package:hyttahub/proto/site_events.pb.dart';
import 'package:hyttahub/proto/site_replay_bloc.pb.dart';
import 'package:hyttahub/site_blocs/site_replay.dart';
import 'package:hyttahub/utilities/app_wrapper_util.dart';
import 'package:protobuf/protobuf.dart';

export 'package:hyttahub/common_blocs/event_writer.dart';
export 'package:hyttahub/common_blocs/optimistic_adapter.dart';
export 'package:hyttahub/proto/optimistic_replay.pb.dart';

/// One submitted move between [BaseOptimisticBloc.submit] and its echo.
class _Entry {
  _Entry({
    required this.version,
    required this.encoded,
    required this.optimistic,
    required this.reportErrors,
    required this.tag,
    required this.author,
    required this.event,
    required this.appEvent,
  });

  /// Mutable only while unwritten: see [BaseOptimisticBloc._renumberQueued].
  int version;
  String encoded;
  final bool optimistic;
  final bool reportErrors;
  final String tag;
  final int author;

  /// Decoded once at submit, so re-folding never re-parses bytes.
  final GeneratedMessage event;

  /// The packed app event, kept to re-encode under a new version.
  final Uint8List appEvent;
  bool written = false;

  PendingSubmission toProto() => PendingSubmission(
    version: version,
    encoded: encoded,
    optimistic: optimistic,
    reportErrors: reportErrors,
    tag: tag,
    written: written,
  );
}

/// Optimistic submission for one site: version allocation, a FIFO write
/// queue, echo matching, pending timeout and rollback, plus the predicted
/// (effective) game state a board renders from.
///
/// Composes with, rather than replaces, the authoritative replay blocs: it
/// reads the app's replay bloc ([R]) and the [SiteReplayBlocState] and is
/// never hydrated, so nothing predicted can be persisted. The effective state
/// is always `fold(predict, authoritative, optimistic pending entries)`,
/// recomputed whenever either side changes, and re-emitted on every
/// authoritative update so a board needs no other stream.
///
/// No handler awaits anything. Writes run as fire-and-forget futures that
/// report back by adding [OptimisticBlocEvent_WriteCompleted], so every
/// transition is synchronous and atomic.
///
/// See OPTIMISTIC_REPLAY.md, Part 1.
abstract class BaseOptimisticBloc<
  S extends GeneratedMessage,
  R extends GeneratedMessage
>
    extends Bloc<OptimisticBlocEvent, S> {
  BaseOptimisticBloc(
    super.initialState, {
    required this.siteId,
    required StateStreamable<R> appReplay,
    required StateStreamable<SiteReplayBlocState> siteReplay,
    StateStreamable<AllowedEmailsBlocState>? allowedEmails,
    StateStreamable<AuthBlocState>? auth,
    EventWriter? writer,
    Duration? pendingTimeout,
    this.indicatorDecay = const Duration(seconds: 4),
    this.abandonedWriteCap = const Duration(seconds: 10),
  }) : _appReplay = appReplay,
       _siteReplay = siteReplay,
       _allowedEmails = allowedEmails,
       _auth = auth,
       writer = writer ?? StorageEventWriter(),
       pendingTimeout = pendingTimeout ?? defaultPendingTimeout() {
    on<OptimisticBlocEvent>(_onEvent, transformer: _sequential());

    _subscriptions.add(appReplay.stream.listen((_) => _authoritativeChanged()));
    _subscriptions.add(
      siteReplay.stream.listen((_) => _authoritativeChanged()),
    );
    _authoritativeChanged();
  }

  static EventTransformer<E> _sequential<E>() =>
      (events, mapper) => events.asyncExpand(mapper);

  /// Fallback pending timeout when no resync interval is configured.
  static const Duration fallbackPendingTimeout = Duration(seconds: 15);

  /// Headroom over the resync interval: an echo the realtime stream dropped
  /// is recovered by the next resync, so give that a chance first.
  static const Duration pendingTimeoutSlack = Duration(seconds: 2);

  /// `resyncInterval + 2 s`, or [fallbackPendingTimeout] when there is no
  /// resync (e.g. Firestore).
  static Duration defaultPendingTimeout() {
    final interval = HyttaHubOptions.resyncInterval;
    return interval == null
        ? fallbackPendingTimeout
        : interval + pendingTimeoutSlack;
  }

  final String siteId;
  final EventWriter writer;

  /// How long a submission waits for its echo before being rolled back.
  final Duration pendingTimeout;

  /// How long `TIMED_OUT` / `CONFLICT` stays on the indicator.
  final Duration indicatorDecay;

  /// How long a write abandoned by a timeout may keep the write gate closed.
  final Duration abandonedWriteCap;

  final StateStreamable<R> _appReplay;
  final StateStreamable<SiteReplayBlocState> _siteReplay;
  final StateStreamable<AllowedEmailsBlocState>? _allowedEmails;
  final StateStreamable<AuthBlocState>? _auth;
  final List<StreamSubscription<dynamic>> _subscriptions = [];

  // ── Subclass hooks ──────────────────────────────────────────────────────

  /// Builds the app's state message. [meta] is frozen; [effective] is frozen
  /// and must be stored as-is (not copied), so meta-only emissions reuse it.
  S buildState(OptimisticSubmissionMeta meta, GeneratedMessage? effective);

  OptimisticSubmissionMeta stateMeta(S state);
  GeneratedMessage? stateEffective(S state);

  /// Adapter for the current authoritative state; null = nothing playable yet.
  /// Must return the same instance while the game is unchanged: a different
  /// instance is treated as a game change and purges pending entries.
  ErasedOptimisticAdapter? adapterFor(R replayState);

  /// The replay state's base64 event log, keyed by version. Echoes are
  /// matched against it.
  Map<int, String> replayEventsMap(R replayState);

  /// The local player's site member ID. Null = not a member: submits are
  /// rejected (never fall back to another member's ID).
  ///
  /// Default: the `SiteAllowedEmailsBloc` entry for the `AuthBloc` email.
  int? localMemberId() {
    final email = _auth?.state.email ?? '';
    if (email.isEmpty) return null;
    return _allowedEmails?.state.emails[email]?.userId;
  }

  // ── Public API ──────────────────────────────────────────────────────────

  OptimisticSubmissionMeta get meta => stateMeta(state);
  GeneratedMessage? get effective => stateEffective(state);
  Stream<OptimisticSubmissionMeta> get metaStream => stream.map(stateMeta);

  /// Submits [event] (the game's event message E).
  ///
  /// [awaitEcho] keeps it out of the effective state until confirmed (bots).
  /// [reportErrors] false marks failures as silent. [tag] is a UI hint, see
  /// [OptimisticSubmissionMetaX.hasPendingTag].
  void submit(
    GeneratedMessage event, {
    bool awaitEcho = false,
    bool reportErrors = true,
    String tag = '',
  }) {
    add(
      OptimisticBlocEvent(
        submit: OptimisticBlocEvent_SubmitEvent(
          event: event.writeToBuffer(),
          awaitEcho: awaitEcho,
          reportErrors: reportErrors,
          tag: tag,
        ),
      ),
    );
  }

  // ── Internal state ──────────────────────────────────────────────────────

  final List<_Entry> _pending = [];
  ErasedOptimisticAdapter? _adapter;
  GeneratedMessage? _effective;
  bool _isPredicted = false;
  int _authoritativeVersion = 0;

  // Fold cache: the inputs `_effective` was last computed from.
  R? _foldReplay;
  ErasedOptimisticAdapter? _foldAdapter;
  List<int> _foldVersions = const [];

  SyncStatus _status = SyncStatus.SYNC_STATUS_SYNCED;
  int _errorCode = 0;
  bool _silentError = false;
  int _rollbackSeq = 0;
  int _localApplySeq = 0;
  int _rejectedSeq = 0;

  int? _inFlightVersion;
  bool _inFlightAbandoned = false;

  /// Highest version known to be in storage that the replay may not show
  /// yet: acknowledged writes that were rolled back. Only versions known to
  /// exist raise it, so allocation never skips a version.
  int _abandonedFloor = 0;

  /// The payload of the abandoned in-flight write, to recognise its echo.
  String? _abandonedEncoded;

  int _armedSeq = 0;
  Timer? _pendingTimer;
  Timer? _decayTimer;
  Timer? _gateTimer;

  void _authoritativeChanged() {
    if (isClosed) return;
    add(
      OptimisticBlocEvent(
        authoritative: OptimisticBlocEvent_AuthoritativeUpdated(),
      ),
    );
  }

  void _log(String message) {
    if (kDebugMode) print('[Optimistic $siteId] $message');
  }

  void _onEvent(OptimisticBlocEvent event, Emitter<S> emit) {
    switch (event.whichEventType()) {
      case OptimisticBlocEvent_EventType.submit:
        _onSubmit(event.submit, emit);
      case OptimisticBlocEvent_EventType.authoritative:
        _reconcile();
        _emit(emit);
        _drain();
      case OptimisticBlocEvent_EventType.writeCompleted:
        _onWriteCompleted(event.writeCompleted, emit);
      case OptimisticBlocEvent_EventType.pendingTimeout:
        _onPendingTimeout(event.pendingTimeout.armedSeq, emit);
      case OptimisticBlocEvent_EventType.indicatorDecay:
        _onIndicatorDecay(event.indicatorDecay.rollbackSeq, emit);
      case OptimisticBlocEvent_EventType.writeGateTimeout:
        _onWriteGateTimeout(event.writeGateTimeout.version);
      case OptimisticBlocEvent_EventType.notSet:
        break;
    }
  }

  // ── Submit ──────────────────────────────────────────────────────────────

  void _onSubmit(OptimisticBlocEvent_SubmitEvent submit, Emitter<S> emit) {
    // Pick up any authoritative change not yet processed, so the prediction
    // starts from the newest state and the right adapter.
    _reconcile();

    final adapter = _adapter;
    final author = localMemberId();
    final base = _effective;
    if (adapter == null || author == null || base == null) {
      _log(
        'reject: adapter=${adapter != null} author=$author '
        'effective=${base != null}',
      );
      _reject(emit);
      return;
    }

    final GeneratedMessage decoded;
    final GeneratedMessage? next;
    try {
      decoded = adapter.decodeEventErased(submit.event);
      next = adapter.predictErased(base, decoded, author);
    } catch (e) {
      _log('reject: prediction threw $e');
      _reject(emit);
      return;
    }
    if (next == null) {
      _log('reject: handler rejected the event');
      _reject(emit);
      return;
    }

    final version = _allocateVersion();
    final appEvent = Uint8List.fromList(adapter.encodeAppEventErased(decoded));
    final optimistic =
        !submit.awaitEcho &&
        adapter.policyErased(decoded) == PredictionPolicy.optimistic;

    final entry = _Entry(
      version: version,
      encoded: _encode(version, author, appEvent),
      optimistic: optimistic,
      reportErrors: submit.reportErrors,
      tag: submit.tag,
      author: author,
      event: decoded,
      appEvent: appEvent,
    );
    _pending.add(entry);

    if (optimistic) {
      _effective = next..freeze();
      _isPredicted = true;
      _foldVersions = [..._foldVersions, version];
      _localApplySeq++;
    }
    // A validated awaitEcho prediction is discarded; the fold reproduces it
    // once the echo makes it authoritative.

    _status = SyncStatus.SYNC_STATUS_PENDING;
    _errorCode = 0;
    _silentError = false;
    _decayTimer?.cancel();
    _armPendingTimer();
    _log('submit v$version optimistic=$optimistic tag="${submit.tag}"');
    _emit(emit);
    _drain();
  }

  void _reject(Emitter<S> emit) {
    _rejectedSeq++;
    _emit(emit);
  }

  int _allocateVersion() {
    final highestPending = _pending.isEmpty ? 0 : _pending.last.version;
    return math.max(_highestKnownVersion(), highestPending) + 1;
  }

  /// The highest version known to exist: both replays, every listener on
  /// the log (via the writer), and [_abandonedFloor].
  int _highestKnownVersion() => [
    _siteReplay.state.lastVersion,
    _lastVersionOf(replayEventsMap(_appReplay.state)),
    writer.highestKnownVersion(siteId: siteId),
    _abandonedFloor,
  ].reduce(math.max);

  static int _lastVersionOf(Map<int, String> events) =>
      events.keys.fold(0, (p, e) => e > p ? e : p);

  static String _encode(int version, int author, Uint8List appEvent) =>
      base64Encode(
        SiteEvent(
          version: version,
          author: author,
          appEvent: packAppEventWrapper(appEvent),
        ).writeToBuffer(),
      );

  /// Records that [version] is known to be in storage, and moves any queued
  /// entries at or below it up past it.
  void _versionExists(int version) {
    _abandonedFloor = math.max(_abandonedFloor, version);
    _renumberQueued();
  }

  /// Renumbers pending entries that collide with a version known to exist.
  ///
  /// Only called while the write gate was held for an abandoned write, so
  /// every pending entry is unwritten and none is in flight: nothing has
  /// been sent under the old numbers, and re-encoding them is safe.
  void _renumberQueued() {
    if (_pending.isEmpty || _pending.first.version > _abandonedFloor) return;
    assert(_pending.every((e) => !e.written));
    var next = _highestKnownVersion() + 1;
    final remap = <int, int>{};
    for (final e in _pending) {
      remap[e.version] = next;
      e.version = next;
      e.encoded = _encode(next, e.author, e.appEvent);
      next++;
    }
    _foldVersions = [for (final v in _foldVersions) remap[v] ?? v];
    _log('renumbered queued entries: $remap');
  }

  // ── Write queue ─────────────────────────────────────────────────────────

  /// Starts the next unwritten entry's write, if the gate is open.
  void _drain() {
    if (_inFlightVersion != null || isClosed) return;
    _Entry? next;
    for (final e in _pending) {
      if (!e.written) {
        next = e;
        break;
      }
    }
    if (next == null) return;

    final version = next.version;
    final encoded = next.encoded;
    _inFlightVersion = version;
    _inFlightAbandoned = false;

    Future.sync(
      () => writer.write(siteId: siteId, version: version, encoded: encoded),
    ).then(
      (_) {
        if (isClosed) return;
        add(
          OptimisticBlocEvent(
            writeCompleted: OptimisticBlocEvent_WriteCompleted(
              version: version,
              success: true,
            ),
          ),
        );
      },
      onError: (Object error) async {
        _log('write v$version failed: $error');
        // What is stored there now says what really happened.
        String? stored;
        try {
          stored = await writer.readVersion(siteId: siteId, version: version);
        } catch (e) {
          _log('read-back of v$version failed: $e');
        }
        if (isClosed) return;
        if (stored == encoded) {
          _log('write v$version landed after all');
          add(
            OptimisticBlocEvent(
              writeCompleted: OptimisticBlocEvent_WriteCompleted(
                version: version,
                success: true,
              ),
            ),
          );
          return;
        }
        int code;
        try {
          code = writer.errorCodeFor(error).value;
        } catch (_) {
          code = CommonSubmitBlocState_ErrorCode.networkError.value;
        }
        add(
          OptimisticBlocEvent(
            writeCompleted: OptimisticBlocEvent_WriteCompleted(
              version: version,
              success: false,
              errorCode: code,
              versionTaken: stored != null,
            ),
          ),
        );
      },
    );
  }

  void _onWriteCompleted(
    OptimisticBlocEvent_WriteCompleted done,
    Emitter<S> emit,
  ) {
    final version = done.version;
    // Not the write holding the gate: it was released by the gate timeout.
    if (version != _inFlightVersion) return;
    _inFlightVersion = null;
    _gateTimer?.cancel();
    _gateTimer = null;

    if (_inFlightAbandoned) {
      // Purged while in flight. Moves queued meanwhile were numbered as if
      // it never lands, so a failure needs nothing. If the version is now
      // taken (by it or anyone), move them past it; an echo of our own is
      // simply adopted as authoritative.
      _inFlightAbandoned = false;
      _abandonedEncoded = null;
      if (done.success || done.versionTaken) {
        _versionExists(version);
        _emit(emit);
      }
      _drain();
      return;
    }

    final index = _pending.indexWhere((e) => e.version == version);
    if (index == -1) {
      // The echo beat the write acknowledgement and already confirmed it.
      _drain();
      return;
    }

    if (done.success) {
      _pending[index].written = true;
      _emit(emit);
      _drain();
      return;
    }

    // Never write v+1 after v failed: purge everything.
    if (done.versionTaken) {
      // Another event got there first: the server won, as for a conflict
      // seen through the echo (which may well arrive after this).
      _log('rollback: v$version already taken');
      _abandonedFloor = math.max(_abandonedFloor, version);
      _rollback(SyncStatus.SYNC_STATUS_CONFLICT);
    } else {
      _log('rollback: write v$version failed (code ${done.errorCode})');
      final silent = !_pending[index].reportErrors;
      _rollback(SyncStatus.SYNC_STATUS_ERROR);
      _errorCode = done.errorCode;
      _silentError = silent;
    }
    _emit(emit);
    _drain();
  }

  void _onWriteGateTimeout(int version) {
    if (version != _inFlightVersion || !_inFlightAbandoned) return;
    _log('abandoned write v$version never settled; reopening the gate');
    // Unknown outcome. The floor stays put: if it lands late, the next write
    // at its version is rejected (a conflict), which beats leaving a hole.
    _abandonedEncoded = null;
    _inFlightVersion = null;
    _inFlightAbandoned = false;
    _gateTimer = null;
    _drain();
  }

  // ── Echo reconciliation ─────────────────────────────────────────────────

  /// Matches pending entries against the authoritative log, then recomputes
  /// the effective state. Does not emit.
  void _reconcile() {
    final replay = _appReplay.state;
    final adapter = adapterFor(replay);

    if (!identical(adapter, _adapter)) {
      final hadPending = _pending.isNotEmpty;
      _adapter = adapter;
      if (hadPending) {
        _log('rollback: game changed with entries pending');
        _rollback(SyncStatus.SYNC_STATUS_CONFLICT);
      }
    }

    final events = replayEventsMap(replay);
    final lastVersion = _lastVersionOf(events);
    _authoritativeVersion = lastVersion;

    // Our abandoned write landed and its echo beat the acknowledgement: the
    // write is done, so reopen the gate and move queued entries past it
    // instead of treating them as conflicting with our own event.
    final abandoned = _inFlightVersion;
    if (_inFlightAbandoned &&
        abandoned != null &&
        _abandonedEncoded != null &&
        events[abandoned] == _abandonedEncoded) {
      _log('abandoned write v$abandoned landed');
      _inFlightVersion = null;
      _inFlightAbandoned = false;
      _abandonedEncoded = null;
      _gateTimer?.cancel();
      _gateTimer = null;
      _versionExists(abandoned);
    }

    var confirmed = 0;
    var conflict = false;
    for (final entry in _pending) {
      if (entry.version > lastVersion) break;
      if (events[entry.version] == entry.encoded) {
        confirmed++;
      } else {
        // A foreign event at our version, or a hole the replay skipped.
        conflict = true;
        break;
      }
    }

    if (conflict) {
      _log('rollback: conflict at v${_pending[confirmed].version}');
      _rollback(SyncStatus.SYNC_STATUS_CONFLICT);
    } else if (confirmed > 0) {
      _pending.removeRange(0, confirmed);
      if (_pending.isEmpty) {
        _cancelPendingTimer();
      } else {
        _armPendingTimer(); // progress: give the rest a fresh window
      }
    }

    _refold();

    if (_pending.isNotEmpty) {
      _status = SyncStatus.SYNC_STATUS_PENDING;
    } else if (_status == SyncStatus.SYNC_STATUS_PENDING) {
      _status = SyncStatus.SYNC_STATUS_SYNCED;
    }
  }

  /// `effective = fold(predict, authoritative, optimistic pending entries)`,
  /// reusing the previous result when none of its inputs changed.
  void _refold() {
    final replay = _appReplay.state;
    final adapter = _adapter;
    final versions = [
      for (final e in _pending)
        if (e.optimistic) e.version,
    ];

    if (identical(replay, _foldReplay) &&
        identical(adapter, _foldAdapter) &&
        listEquals(versions, _foldVersions)) {
      return;
    }
    _foldReplay = replay;
    _foldAdapter = adapter;
    _foldVersions = versions;

    if (adapter == null) {
      _effective = null;
      _isPredicted = false;
      return;
    }

    var effective = adapter.selectErased(replay);
    var predicted = false;
    if (effective != null) {
      for (final entry in _pending) {
        if (!entry.optimistic) continue;
        GeneratedMessage? next;
        try {
          next = adapter.predictErased(effective!, entry.event, entry.author);
        } catch (e) {
          _log('refold v${entry.version} threw $e');
        }
        if (next == null) {
          // Accepted at submit but not on the newer base. Its echo (or the
          // conflict it causes) settles it; meanwhile show the server.
          _log('refold v${entry.version}: no longer applies, skipped');
          continue;
        }
        effective = next..freeze();
        predicted = true;
      }
    }
    _effective = effective;
    _isPredicted = predicted;
  }

  // ── Timeouts and rollback ───────────────────────────────────────────────

  void _onPendingTimeout(int armedSeq, Emitter<S> emit) {
    if (armedSeq != _armedSeq || _pending.isEmpty) return;
    _log('rollback: no echo after ${pendingTimeout.inSeconds}s');
    _rollback(SyncStatus.SYNC_STATUS_TIMED_OUT);
    _emit(emit);
    unawaited(
      Future.sync(writer.reconnectRealtime).catchError((Object e) {
        _log('reconnectRealtime failed: $e');
      }),
    );
  }

  void _onIndicatorDecay(int rollbackSeq, Emitter<S> emit) {
    if (rollbackSeq != _rollbackSeq || _pending.isNotEmpty) return;
    if (_status != SyncStatus.SYNC_STATUS_TIMED_OUT &&
        _status != SyncStatus.SYNC_STATUS_CONFLICT) {
      return;
    }
    _status = SyncStatus.SYNC_STATUS_SYNCED;
    _emit(emit);
  }

  /// Purges every pending entry and shows the authoritative state.
  ///
  /// `ERROR` stays until the next submit. `TIMED_OUT` and `CONFLICT` decay to
  /// `SYNCED` after [indicatorDecay]: the server simply won.
  void _rollback(SyncStatus status) {
    // Written entries exist in storage even if their echo never arrived; the
    // next move must not reuse their versions. Unwritten ones never will.
    for (final e in _pending) {
      if (e.written) _abandonedFloor = math.max(_abandonedFloor, e.version);
    }
    // A write still in flight may land. Keep the gate closed until it
    // settles, capped by [abandonedWriteCap], but do not number past it:
    // only versions known to exist raise the floor, so this client never
    // leaves a hole. If it lands, queued moves are renumbered past it.
    final inFlight = _inFlightVersion;
    if (inFlight != null && !_inFlightAbandoned) {
      _inFlightAbandoned = true;
      _abandonedEncoded = null;
      for (final e in _pending) {
        if (e.version == inFlight) _abandonedEncoded = e.encoded;
      }
      _gateTimer?.cancel();
      _gateTimer = Timer(abandonedWriteCap, () {
        if (isClosed) return;
        add(
          OptimisticBlocEvent(
            writeGateTimeout: OptimisticBlocEvent_WriteGateTimeout(
              version: inFlight,
            ),
          ),
        );
      });
    }

    _pending.clear();
    _cancelPendingTimer();
    _rollbackSeq++;
    _status = status;
    _errorCode = 0;
    _silentError = false;
    _refold();

    _decayTimer?.cancel();
    _decayTimer = null;
    if (status == SyncStatus.SYNC_STATUS_TIMED_OUT ||
        status == SyncStatus.SYNC_STATUS_CONFLICT) {
      final seq = _rollbackSeq;
      _decayTimer = Timer(indicatorDecay, () {
        if (isClosed) return;
        add(
          OptimisticBlocEvent(
            indicatorDecay: OptimisticBlocEvent_IndicatorDecay(
              rollbackSeq: seq,
            ),
          ),
        );
      });
    }
  }

  void _armPendingTimer() {
    _pendingTimer?.cancel();
    final seq = ++_armedSeq;
    _pendingTimer = Timer(pendingTimeout, () {
      if (isClosed) return;
      add(
        OptimisticBlocEvent(
          pendingTimeout: OptimisticBlocEvent_PendingTimeoutFired(
            armedSeq: seq,
          ),
        ),
      );
    });
  }

  void _cancelPendingTimer() {
    _pendingTimer?.cancel();
    _pendingTimer = null;
    _armedSeq++; // any timer event already queued is now stale
  }

  // ── Emission ────────────────────────────────────────────────────────────

  void _emit(Emitter<S> emit) {
    final meta = OptimisticSubmissionMeta(
      status: _status,
      pending: [for (final e in _pending) e.toProto()],
      errorCode: _errorCode,
      silentError: _silentError,
      rollbackSeq: _rollbackSeq,
      localApplySeq: _localApplySeq,
      authoritativeVersion: _authoritativeVersion,
      isPredicted: _isPredicted,
      rejectedSeq: _rejectedSeq,
    )..freeze();

    final current = state;
    if (identical(stateEffective(current), _effective) &&
        stateMeta(current) == meta) {
      return; // nothing changed; skip the deep comparison Bloc would do
    }
    emit(buildState(meta, _effective)..freeze());
  }

  @override
  Future<void> close() async {
    // Timers first and synchronously, so none can fire while we await.
    _pendingTimer?.cancel();
    _decayTimer?.cancel();
    _gateTimer?.cancel();
    final subscriptions = List.of(_subscriptions);
    _subscriptions.clear();
    for (final s in subscriptions) {
      await s.cancel();
    }
    // An in-flight write's completion is dropped by its isClosed check.
    return super.close();
  }
}
