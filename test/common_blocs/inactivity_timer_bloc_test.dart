// Copyright (c) 2026 bjorge

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hyttahub/common_blocs/inactivity_timer_bloc.dart';

const hidden = InactivityTimerState_Phase.PHASE_HIDDEN;
const counting = InactivityTimerState_Phase.PHASE_COUNTING;
const expired = InactivityTimerState_Phase.PHASE_EXPIRED;

/// Fast-debug durations, as alacarte's binder sends them: 5 s idle, 5 s
/// countdown, 10 s extension.
InactivityTimerInput fast(String token, {bool waiting = true}) =>
    InactivityTimerInput(
      active: true,
      token: token,
      waitingOnOther: waiting,
      idleMs: 5000,
      countdownMs: 5000,
      extensionMs: 10000,
    );

/// Runs [body] in fake time with a bloc whose clock follows that time, and
/// records every emitted state.
void withTimer(
  void Function(
    FakeAsync async,
    InactivityTimerBloc bloc,
    List<InactivityTimerState> emitted,
  )
  body,
) {
  fakeAsync((async) {
    final start = DateTime(2026, 1, 1, 12);
    final bloc = InactivityTimerBloc(clock: () => start.add(async.elapsed));
    final emitted = <InactivityTimerState>[];
    final sub = bloc.stream.listen(emitted.add);
    body(async, bloc, emitted);
    sub.cancel();
    bloc.close();
    async.flushMicrotasks();
  });
}

void main() {
  group('InactivityTimerBloc', () {
    test('hidden -> counting -> expired, then "Keep waiting"', () {
      withTimer((async, bloc, emitted) {
        bloc.setInput(fast('1:0'));
        async.flushMicrotasks();
        expect(bloc.state.phase, hidden);
        expect(bloc.state.canClaim, isFalse);
        expect(bloc.state.isWaitingOnOther, isTrue);

        async.elapse(const Duration(seconds: 6));
        expect(bloc.state.phase, counting);
        expect(bloc.state.secondsRemaining, 4);
        expect(bloc.state.canClaim, isFalse);

        async.elapse(const Duration(seconds: 5));
        expect(bloc.state.phase, expired);
        expect(bloc.state.canClaim, isTrue);
        expect(bloc.state.waitedMs.toInt(), 10000);

        bloc.extend();
        async.flushMicrotasks();
        expect(bloc.state.phase, counting);
        expect(bloc.state.secondsRemaining, 10);
        expect(bloc.state.canClaim, isFalse);

        async.elapse(const Duration(seconds: 10));
        expect(bloc.state.phase, expired);
        expect(bloc.state.canClaim, isTrue);
      });
    });

    test('defaults are 30 s idle, 30 s countdown, 60 s extension', () {
      withTimer((async, bloc, emitted) {
        bloc.setInput(InactivityTimerInput(active: true, token: 't'));
        async.elapse(const Duration(seconds: 29));
        expect(bloc.state.phase, hidden);
        async.elapse(const Duration(seconds: 1));
        expect(bloc.state.phase, counting);
        expect(bloc.state.secondsRemaining, 30);
        async.elapse(const Duration(seconds: 30));
        expect(bloc.state.phase, expired);
        expect(bloc.state.extensionMs, 60000);
        bloc.extend();
        async.flushMicrotasks();
        expect(bloc.state.secondsRemaining, 60);
      });
    });

    test('the player to move sees expiry but cannot claim', () {
      withTimer((async, bloc, emitted) {
        bloc.setInput(fast('1:0', waiting: false));
        async.elapse(const Duration(seconds: 11));
        expect(bloc.state.phase, expired);
        expect(bloc.state.isWaitingOnOther, isFalse);
        expect(bloc.state.canClaim, isFalse);
      });
    });

    test('show_full counts down the full extension from the start', () {
      withTimer((async, bloc, emitted) {
        bloc.setInput(
          InactivityTimerInput(
            active: true,
            token: '1:0',
            waitingOnOther: true,
            showFull: true,
          ),
        );
        async.flushMicrotasks();
        expect(bloc.state.phase, counting);
        expect(bloc.state.secondsRemaining, 60);

        async.elapse(const Duration(seconds: 15));
        expect(bloc.state.secondsRemaining, 45);

        async.elapse(const Duration(seconds: 46));
        expect(bloc.state.phase, expired);
        expect(bloc.state.canClaim, isTrue);
      });
    });

    test('a new token restarts the clock', () {
      withTimer((async, bloc, emitted) {
        bloc.setInput(fast('1:0'));
        async.elapse(const Duration(seconds: 8));
        expect(bloc.state.phase, counting);

        bloc.setInput(fast('2:0'));
        async.flushMicrotasks();
        expect(bloc.state.phase, hidden);

        async.elapse(const Duration(seconds: 4));
        expect(bloc.state.phase, hidden);
        async.elapse(const Duration(seconds: 1));
        expect(bloc.state.phase, counting);
      });
    });

    test('the same token does not restart the clock', () {
      withTimer((async, bloc, emitted) {
        bloc.setInput(fast('1:0'));
        async.elapse(const Duration(seconds: 3));
        bloc.setInput(fast('1:0'));
        async.elapse(const Duration(seconds: 3));
        expect(bloc.state.phase, counting);
        expect(bloc.state.secondsRemaining, 4);
      });
    });

    test('inactive clears the state and stops the clock', () {
      withTimer((async, bloc, emitted) {
        bloc.setInput(fast('1:0'));
        async.elapse(const Duration(seconds: 8));
        expect(bloc.state.phase, counting);

        bloc.setInput(InactivityTimerInput(active: false, token: '1:0'));
        async.flushMicrotasks();
        expect(bloc.state, InactivityTimerState());

        final count = emitted.length;
        async.elapse(const Duration(minutes: 5));
        expect(emitted.length, count);

        // "Keep waiting" does nothing while inactive.
        bloc.extend();
        async.flushMicrotasks();
        expect(bloc.state.phase, hidden);
      });
    });

    test('a new bloc starts a fresh countdown: nothing is persisted', () {
      withTimer((async, bloc, emitted) {
        bloc.setInput(fast('5:1'));
        async.elapse(const Duration(seconds: 11));
        expect(bloc.state.phase, expired);
      });
      withTimer((async, bloc, emitted) {
        bloc.setInput(fast('5:1'));
        async.flushMicrotasks();
        expect(bloc.state.phase, hidden);
        expect(bloc.state.waitedMs.toInt(), 0);
        expect(bloc.state.canClaim, isFalse);
      });
    });

    test('the hidden phase emits nothing while it waits', () {
      withTimer((async, bloc, emitted) {
        bloc.setInput(InactivityTimerInput(active: true, token: 't'));
        async.flushMicrotasks();
        final afterInput = emitted.length;
        expect(afterInput, 1);

        async.elapse(const Duration(seconds: 29, milliseconds: 999));
        expect(emitted.length, afterInput);
        expect(bloc.state.phase, hidden);
      });
    });

    test('counting emits once per second; expiry stops the ticker', () {
      withTimer((async, bloc, emitted) {
        bloc.setInput(fast('1:0'));
        async.elapse(const Duration(seconds: 5));
        expect(bloc.state.phase, counting);
        final atCountdown = emitted.length;

        async.elapse(const Duration(seconds: 5));
        expect(bloc.state.phase, expired);
        // 4, 3, 2, 1 then expired.
        expect(emitted.length - atCountdown, 5);
        expect(
          emitted.skip(atCountdown).map((s) => s.secondsRemaining).toList(),
          [4, 3, 2, 1, 0],
        );

        final atExpiry = emitted.length;
        async.elapse(const Duration(minutes: 5));
        expect(emitted.length, atExpiry);
        expect(bloc.state.waitedMs.toInt(), 10000);
        // The live value keeps counting for the claim.
        expect(bloc.currentWaitedMs, 10000 + 5 * 60 * 1000);
      });
    });
  });

  group('StreamInactivityTimerBinder', () {
    test('forwards input on trigger, only when it changed', () {
      fakeAsync((async) {
        final bloc = _CountingTimerBloc();
        final inputs = <InactivityTimerInput>[];
        final sub = bloc.stream.listen((_) {});
        var token = 'a';
        final trigger = Stream<int>.periodic(
          const Duration(seconds: 1),
          (i) => i,
        ).take(3);
        final binder = StreamInactivityTimerBinder(
          timer: bloc,
          triggers: [trigger],
          compute: () {
            final input = InactivityTimerInput(active: true, token: token);
            inputs.add(input);
            return input;
          },
        );
        async.flushMicrotasks();
        expect(inputs.length, 1); // computed at construction

        expect(bloc.inputEvents, 1);

        async.elapse(const Duration(seconds: 1));
        expect(inputs.length, 2); // recomputed...
        expect(bloc.inputEvents, 1); // ...but unchanged, so not forwarded
        token = 'b';
        async.elapse(const Duration(seconds: 1));
        expect(inputs.length, 3);
        expect(bloc.inputEvents, 2);
        expect(bloc.state.phase, hidden);

        binder.close();
        sub.cancel();
        bloc.close();
        async.flushMicrotasks();
      });
    });
  });
}

class _CountingTimerBloc extends InactivityTimerBloc {
  int inputEvents = 0;

  @override
  void onEvent(InactivityTimerEvent event) {
    super.onEvent(event);
    if (event.hasInput()) inputEvents++;
  }
}
