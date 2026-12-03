// Copyright (c) 2026 bjorge

import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:fixnum/fixnum.dart';
import 'package:hyttahub/proto/optimistic_replay.pb.dart';

export 'package:hyttahub/proto/optimistic_replay.pb.dart'
    show
        InactivityTimerEvent,
        InactivityTimerInput,
        InactivityTimerState,
        InactivityTimerState_Phase;

/// Turn inactivity clock for one site.
///
/// Knows nothing about games: an app's [InactivityTimerBinder] applies its
/// turn rules and feeds [InactivityTimerInput]s. A change of
/// [InactivityTimerInput.token] restarts the clock. After `idle_ms` the
/// countdown shows; after a further `countdown_ms` the phase is expired and,
/// for the waiting player, [InactivityTimerState.canClaim] is set. "Keep
/// waiting" ([extend]) restarts a visible countdown of `extension_ms`.
///
/// Nothing is persisted: the anchor dies with the bloc, so leaving the game
/// or restarting the app starts a fresh idle + countdown.
///
/// Idle optimization: while hidden only a single one-shot timer is armed and
/// nothing is emitted. The 1 Hz ticker runs only while counting, and stops at
/// expiry. [InactivityTimerState.waitedMs] is therefore frozen at the moment
/// of expiry; use [currentWaitedMs] for the value to send with a claim.
class InactivityTimerBloc
    extends Bloc<InactivityTimerEvent, InactivityTimerState> {
  InactivityTimerBloc({DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      super(InactivityTimerState()..freeze()) {
    on<InactivityTimerEvent>(_onEvent);
  }

  static const Duration defaultIdle = Duration(seconds: 30);
  static const Duration defaultCountdown = Duration(seconds: 30);
  static const Duration defaultExtension = Duration(seconds: 60);

  final DateTime Function() _clock;

  Timer? _timer;
  InactivityTimerInput _input = InactivityTimerInput();
  String _token = '';
  int _anchorMs = 0;
  int _extendedAtMs = 0;

  int get _nowMs => _clock().millisecondsSinceEpoch;
  int get _idleMs =>
      _input.idleMs > 0 ? _input.idleMs : defaultIdle.inMilliseconds;
  int get _countdownMs => _input.countdownMs > 0
      ? _input.countdownMs
      : defaultCountdown.inMilliseconds;
  int get _extensionMs => _input.extensionMs > 0
      ? _input.extensionMs
      : defaultExtension.inMilliseconds;

  /// Milliseconds since the anchor, read now. 0 when inactive.
  int get currentWaitedMs => _anchorMs == 0 ? 0 : _nowMs - _anchorMs;

  /// Updates the inputs. Call from the binder whenever they change.
  void setInput(InactivityTimerInput input) =>
      add(InactivityTimerEvent(input: input));

  /// "Keep waiting".
  void extend() => add(InactivityTimerEvent(extend: true));

  void _onEvent(
    InactivityTimerEvent event,
    Emitter<InactivityTimerState> emit,
  ) {
    switch (event.whichEventType()) {
      case InactivityTimerEvent_EventType.input:
        _onInput(event.input);
      case InactivityTimerEvent_EventType.extend:
        if (!_input.active || _anchorMs == 0) return;
        _extendedAtMs = _nowMs;
      case InactivityTimerEvent_EventType.tick:
        break;
      case InactivityTimerEvent_EventType.notSet:
        return;
    }
    _evaluate(emit);
  }

  void _onInput(InactivityTimerInput input) {
    _input = input;
    if (!input.active) {
      _token = '';
      _anchorMs = 0;
      _extendedAtMs = 0;
      return;
    }
    if (input.token != _token) {
      _token = input.token;
      _anchorMs = _nowMs;
      _extendedAtMs = input.showFull ? _anchorMs : 0;
    } else if (input.showFull && _extendedAtMs == 0) {
      _extendedAtMs = _anchorMs;
    }
  }

  void _evaluate(Emitter<InactivityTimerState> emit) {
    _timer?.cancel();
    _timer = null;

    if (!_input.active || _anchorMs == 0) {
      _emit(emit, InactivityTimerState());
      return;
    }

    final now = _nowMs;
    final elapsed = now - _anchorMs;
    // showFull anchors the extension at the anchor itself, so the opening
    // countdown runs for the extension, not idle + countdown.
    final deadline = _extendedAtMs > 0
        ? _extendedAtMs + _extensionMs
        : _anchorMs + _idleMs + _countdownMs;

    final InactivityTimerState_Phase phase;
    if (now >= deadline) {
      phase = InactivityTimerState_Phase.PHASE_EXPIRED;
    } else if (_extendedAtMs > 0 || elapsed >= _idleMs) {
      phase = InactivityTimerState_Phase.PHASE_COUNTING;
    } else {
      phase = InactivityTimerState_Phase.PHASE_HIDDEN;
    }

    switch (phase) {
      case InactivityTimerState_Phase.PHASE_HIDDEN:
        // One shot to the start of the countdown; nothing ticks meanwhile.
        _schedule(Duration(milliseconds: _idleMs - elapsed));
        _emit(
          emit,
          InactivityTimerState(
            isWaitingOnOther: _input.waitingOnOther,
            extensionMs: _extensionMs,
          ),
        );
      case InactivityTimerState_Phase.PHASE_COUNTING:
        final remainingMs = deadline - now;
        // Tick on the second boundary of the remaining time, so the display
        // changes exactly when the rounded-up seconds do.
        final toNextSecond = remainingMs % 1000 == 0
            ? 1000
            : remainingMs % 1000;
        _schedule(Duration(milliseconds: toNextSecond));
        _emit(
          emit,
          InactivityTimerState(
            phase: phase,
            secondsRemaining: (remainingMs / 1000).ceil().clamp(0, 3600),
            waitedMs: Int64(elapsed),
            isWaitingOnOther: _input.waitingOnOther,
            extensionMs: _extensionMs,
          ),
        );
      case InactivityTimerState_Phase.PHASE_EXPIRED:
        // Stays expired until the token changes or the waiter extends.
        if (state.phase == InactivityTimerState_Phase.PHASE_EXPIRED &&
            state.isWaitingOnOther == _input.waitingOnOther) {
          return; // keep the waited_ms captured at expiry
        }
        _emit(
          emit,
          InactivityTimerState(
            phase: phase,
            waitedMs: Int64(elapsed),
            isWaitingOnOther: _input.waitingOnOther,
            canClaim: _input.waitingOnOther,
            extensionMs: _extensionMs,
          ),
        );
      default:
        break;
    }
  }

  void _schedule(Duration delay) {
    _timer = Timer(delay, () {
      if (!isClosed) add(InactivityTimerEvent(tick: true));
    });
  }

  void _emit(Emitter<InactivityTimerState> emit, InactivityTimerState next) {
    if (next == state) return;
    emit(next..freeze());
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}

/// App code that turns app state into [InactivityTimerInput]s for an
/// [InactivityTimerBloc]: which turn it is, who is waiting, whether the timer
/// applies at all (game over, vs-bot, spectators), and durations.
///
/// Created by `OptimisticReplayScope` through an injected builder, and closed
/// with it.
abstract class InactivityTimerBinder {
  Future<void> close();
}

/// [InactivityTimerBinder] that recomputes its input whenever any of
/// [triggers] emits, and forwards it when it changed.
///
/// ```dart
/// StreamInactivityTimerBinder(
///   timer: timerBloc,
///   triggers: [appReplay.stream, optimisticBloc.metaStream],
///   compute: () => InactivityTimerInput(active: ..., token: ...),
/// );
/// ```
class StreamInactivityTimerBinder implements InactivityTimerBinder {
  StreamInactivityTimerBinder({
    required this.timer,
    required List<Stream<Object?>> triggers,
    required InactivityTimerInput Function() compute,
  }) : _compute = compute {
    for (final s in triggers) {
      _subscriptions.add(s.listen((_) => refresh()));
    }
    refresh();
  }

  final InactivityTimerBloc timer;
  final InactivityTimerInput Function() _compute;
  final List<StreamSubscription<Object?>> _subscriptions = [];
  InactivityTimerInput? _last;

  /// Recomputes and forwards the input if it changed. Call directly for
  /// inputs that have no stream.
  void refresh() {
    if (timer.isClosed) return;
    final next = _compute()..freeze();
    if (next == _last) return;
    _last = next;
    timer.setInput(next);
  }

  @override
  Future<void> close() async {
    for (final s in _subscriptions) {
      await s.cancel();
    }
    _subscriptions.clear();
  }
}
