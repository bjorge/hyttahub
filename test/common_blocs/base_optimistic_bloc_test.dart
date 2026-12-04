// Copyright (c) 2026 bjorge
//
// Test messages live in test/models/optimistic_test.proto. Regenerate with:
//
//   podman run --rm -i \
//     -v "$PWD/example/tictactoe/tools/protobuf-compiler/compile_proto.sh:/workspace/compile_proto.sh:ro" \
//     -v "$PWD/test/models:/workspace/proto_input:ro" \
//     -v "$PWD/lib/models:/workspace/hyttahub_models:ro" \
//     -v "$PWD/test/proto:/workspace/flutter_output" \
//     localhost/protobuf-compiler-image /workspace/compile_proto.sh

import 'dart:async';
import 'dart:convert';

import 'package:bloc/bloc.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hyttahub/common_blocs/base_optimistic_bloc.dart';
import 'package:hyttahub/proto/allowed_emails_bloc.pb.dart';
import 'package:hyttahub/proto/auth_bloc.pb.dart';
import 'package:hyttahub/proto/common_blocs.pb.dart';
import 'package:hyttahub/proto/site_events.pb.dart';
import 'package:hyttahub/proto/site_replay_bloc.pb.dart';
import 'package:hyttahub/utilities/app_wrapper_util.dart';
import 'package:protobuf/protobuf.dart';

import '../proto/optimistic_test.pb.dart';

const me = 'me@example.com';
const myId = 7;

// ── Fakes ────────────────────────────────────────────────────────────────

class ValueCubit<T> extends Cubit<T> {
  ValueCubit(super.initialState);
  void set(T value) => emit(value);
}

class PermissionError implements Exception {}

class WriteCall {
  WriteCall(this.version, this.encoded);
  final int version;
  final String encoded;
  final Completer<void> completer = Completer<void>();
  void succeed() => completer.complete();
  void fail([Object? error]) => completer.completeError(error ?? 'offline');
}

class FakeWriter extends EventWriter {
  final List<WriteCall> calls = [];
  int reconnects = 0;
  bool throwSynchronously = false;

  /// What [readVersion] finds in storage, by version.
  final Map<int, String> stored = {};
  bool readFails = false;

  @override
  Future<void> write({
    required String siteId,
    required int version,
    required String encoded,
  }) {
    if (throwSynchronously) throw StateError('writer exploded');
    final call = WriteCall(version, encoded);
    calls.add(call);
    return call.completer.future;
  }

  @override
  CommonSubmitBlocState_ErrorCode errorCodeFor(Object error) =>
      error is PermissionError
      ? CommonSubmitBlocState_ErrorCode.permissionDenied
      : CommonSubmitBlocState_ErrorCode.networkError;

  @override
  Future<String?> readVersion({
    required String siteId,
    required int version,
  }) async {
    if (readFails) throw StateError('still offline');
    return stored[version];
  }

  @override
  Future<void> reconnectRealtime() async => reconnects++;

  /// What another listener on the log has seen.
  int known = 0;

  @override
  int highestKnownVersion({required String siteId}) => known;
}

/// A move appends `append` to the game's text.
class TestAdapter extends OptimisticAdapter<TestGame, TestGameEvent> {
  @override
  TestGame? select(GeneratedMessage replayState) {
    final r = replayState as TestReplayState;
    return r.hasGame() ? r.game : null;
  }

  @override
  TestGameEvent decodeEvent(List<int> bytes) => TestGameEvent.fromBuffer(bytes);

  @override
  List<int> encodeAppEvent(TestGameEvent event) => event.writeToBuffer();

  @override
  TestGame? predict(TestGame base, TestGameEvent event, int author) =>
      event.reject ? null : apply(base, event);

  @override
  PredictionPolicy policy(TestGameEvent event) => event.awaitEchoPolicy
      ? PredictionPolicy.awaitEcho
      : PredictionPolicy.optimistic;

  static TestGame apply(TestGame base, TestGameEvent event) => base.deepCopy()
    ..text = base.text + event.append
    ..moves = base.moves + 1;
}

class TestOptimisticBloc
    extends BaseOptimisticBloc<TestOptimisticState, TestReplayState> {
  TestOptimisticBloc({
    required super.appReplay,
    required super.siteReplay,
    required super.allowedEmails,
    required super.auth,
    required super.writer,
    required this.adapters,
  }) : super(
         TestOptimisticState()..freeze(),
         siteId: 'site1',
         pendingTimeout: const Duration(seconds: 15),
       );

  final Map<String, TestAdapter> adapters;

  @override
  TestOptimisticState buildState(
    OptimisticSubmissionMeta meta,
    GeneratedMessage? effective,
  ) {
    final s = TestOptimisticState(meta: meta);
    if (effective != null) s.effective = effective as TestGame;
    return s;
  }

  @override
  OptimisticSubmissionMeta stateMeta(TestOptimisticState state) => state.meta;

  @override
  GeneratedMessage? stateEffective(TestOptimisticState state) =>
      state.hasEffective() ? state.effective : null;

  @override
  ErasedOptimisticAdapter? adapterFor(TestReplayState replayState) =>
      adapters[replayState.gameType];

  @override
  Map<int, String> replayEventsMap(TestReplayState replayState) =>
      replayState.events;
}

// ── Harness ──────────────────────────────────────────────────────────────

class Harness {
  Harness(this.async) {
    appReplay = ValueCubit(
      TestReplayState(gameType: 'a', game: TestGame())..freeze(),
    );
    siteReplay = ValueCubit(SiteReplayBlocState()..freeze());
    allowedEmails = ValueCubit(
      AllowedEmailsBlocState(
        state: AllowedEmailsBlocState_State.success,
        emails: {me: AllowedEmailsBlocState_UserInfo(userId: myId)}.entries,
      )..freeze(),
    );
    auth = ValueCubit(AuthBlocState(email: me)..freeze());
    bloc = TestOptimisticBloc(
      appReplay: appReplay,
      siteReplay: siteReplay,
      allowedEmails: allowedEmails,
      auth: auth,
      writer: writer,
      adapters: {'a': adapterA, 'b': adapterB},
    );
    settle();
  }

  final FakeAsync async;
  final writer = FakeWriter();
  final adapterA = TestAdapter();
  final adapterB = TestAdapter();
  late final ValueCubit<TestReplayState> appReplay;
  late final ValueCubit<SiteReplayBlocState> siteReplay;
  late final ValueCubit<AllowedEmailsBlocState> allowedEmails;
  late final ValueCubit<AuthBlocState> auth;
  late final TestOptimisticBloc bloc;

  OptimisticSubmissionMeta get meta => bloc.state.meta;
  TestGame? get effective =>
      bloc.state.hasEffective() ? bloc.state.effective : null;
  String? get text => effective?.text;

  void settle() => async.flushMicrotasks();

  void submit(
    String append, {
    bool awaitEcho = false,
    bool awaitEchoPolicy = false,
    bool reject = false,
    bool reportErrors = true,
    String tag = '',
  }) {
    bloc.submit(
      TestGameEvent(
        append: append,
        awaitEchoPolicy: awaitEchoPolicy,
        reject: reject,
      ),
      awaitEcho: awaitEcho,
      reportErrors: reportErrors,
      tag: tag,
    );
    settle();
  }

  /// The server replays [encoded] at [version], as AppReplayBloc would.
  void serverEvent(int version, String encoded) {
    final next = appReplay.state.deepCopy()..events[version] = encoded;
    final siteEvent = SiteEvent.fromBuffer(base64Decode(encoded));
    final event = unpackAppEventWrapper(
      siteEvent.appEvent,
      TestGameEvent.create,
    );
    next.game = TestAdapter.apply(next.game, event);
    appReplay.set(next..freeze());
    settle();
  }

  /// Echoes our own pending write at [version].
  void echo(int version) => serverEvent(
    version,
    writer.calls.firstWhere((c) => c.version == version).encoded,
  );

  /// Another client's event at [version].
  void foreign(int version, String append) {
    final siteEvent = SiteEvent(
      version: version,
      author: 99,
      appEvent: packAppEventWrapper(
        TestGameEvent(append: append).writeToBuffer(),
      ),
    );
    serverEvent(version, base64Encode(siteEvent.writeToBuffer()));
  }

  void succeed(int index) {
    writer.calls[index].succeed();
    settle();
  }

  void fail(int index, [Object? error]) {
    writer.calls[index].fail(error);
    settle();
  }

  void dispose() {
    bloc.close();
    settle();
  }
}

void run(void Function(Harness h) body) {
  fakeAsync((async) {
    final h = Harness(async);
    body(h);
    h.dispose();
  });
}

// ── Tests ────────────────────────────────────────────────────────────────

void main() {
  group('submit', () {
    test('optimistic: shown at once, written, then confirmed by echo', () {
      run((h) {
        expect(h.text, '');
        expect(h.meta.status, SyncStatus.SYNC_STATUS_SYNCED);

        h.submit('x');
        expect(h.text, 'x');
        expect(h.meta.status, SyncStatus.SYNC_STATUS_PENDING);
        expect(h.meta.localApplySeq, 1);
        expect(h.meta.isPredicted, isTrue);
        expect(h.meta.pending.single.version, 1);
        expect(h.meta.pending.single.optimistic, isTrue);
        expect(h.meta.pending.single.written, isFalse);

        // The written event is signed by the local member.
        final call = h.writer.calls.single;
        expect(call.version, 1);
        final siteEvent = SiteEvent.fromBuffer(base64Decode(call.encoded));
        expect(siteEvent.version, 1);
        expect(siteEvent.author, myId);
        expect(h.meta.pending.single.encoded, call.encoded);

        h.succeed(0);
        expect(h.meta.pending.single.written, isTrue);
        expect(h.meta.status, SyncStatus.SYNC_STATUS_PENDING);

        h.echo(1);
        expect(h.meta.pending, isEmpty);
        expect(h.meta.status, SyncStatus.SYNC_STATUS_SYNCED);
        expect(h.meta.isPredicted, isFalse);
        expect(h.meta.authoritativeVersion, 1);
        expect(h.text, 'x');
        expect(h.meta.rollbackSeq, 0);
      });
    });

    test('awaitEcho policy: validated, queued, but not shown until echo', () {
      run((h) {
        h.submit('x', awaitEchoPolicy: true);
        expect(h.text, '');
        expect(h.meta.localApplySeq, 0);
        expect(h.meta.isPredicted, isFalse);
        expect(h.meta.pending.single.optimistic, isFalse);
        expect(h.writer.calls, hasLength(1));

        h.succeed(0);
        h.echo(1);
        expect(h.text, 'x');
        expect(h.meta.status, SyncStatus.SYNC_STATUS_SYNCED);
      });
    });

    test('await_echo overrides an optimistic policy (bots)', () {
      run((h) {
        h.submit('b', awaitEcho: true, reportErrors: false);
        expect(h.text, '');
        expect(h.meta.pending.single.optimistic, isFalse);
        expect(h.meta.pending.single.reportErrors, isFalse);
        expect(h.meta.localApplySeq, 0);
      });
    });

    test('tags are reported for every queued entry', () {
      run((h) {
        h.submit('a');
        h.submit('b', tag: 'ending_turn');
        expect(h.meta.hasPendingTag('ending_turn'), isTrue);
        expect(h.meta.hasPendingTag('picking_stock'), isFalse);
      });
    });

    test('prediction invariant holds after a partial confirmation', () {
      run((h) {
        h.submit('a');
        h.submit('b');
        h.submit('c');
        expect(h.text, 'abc');
        expect(h.meta.localApplySeq, 3);

        h.succeed(0);
        h.echo(1);
        // Server has 'a'; 'b' and 'c' are folded on top of it.
        expect(h.appReplay.state.game.text, 'a');
        expect(h.text, 'abc');
        expect(h.meta.pending.map((p) => p.version), [2, 3]);
        expect(h.meta.isPredicted, isTrue);
        expect(h.meta.status, SyncStatus.SYNC_STATUS_PENDING);
      });
    });

    test('an opponent event refolds pending moves on the new state', () {
      run((h) {
        h.foreign(1, 'o');
        h.submit('m');
        expect(h.meta.pending.single.version, 2);
        expect(h.text, 'om');
      });
    });
  });

  group('write queue', () {
    test('one write in flight, FIFO order', () {
      run((h) {
        h.submit('a');
        h.submit('b');
        h.submit('c');
        expect(h.writer.calls.map((c) => c.version), [1]);

        h.succeed(0);
        expect(h.writer.calls.map((c) => c.version), [1, 2]);
        h.succeed(1);
        expect(h.writer.calls.map((c) => c.version), [1, 2, 3]);
        h.succeed(2);
        expect(h.meta.pending.every((p) => p.written), isTrue);
      });
    });

    test('a failed write purges the queue and rolls back', () {
      run((h) {
        h.submit('a');
        h.submit('b');
        h.submit('c');
        h.fail(0);

        // v2 and v3 are never written after v1 failed.
        expect(h.writer.calls, hasLength(1));
        expect(h.meta.pending, isEmpty);
        expect(h.text, '');
        expect(h.meta.isPredicted, isFalse);
        expect(h.meta.status, SyncStatus.SYNC_STATUS_ERROR);
        expect(
          h.meta.errorCode,
          CommonSubmitBlocState_ErrorCode.networkError.value,
        );
        expect(h.meta.silentError, isFalse);
        expect(h.meta.rollbackSeq, 1);

        // ERROR does not decay on its own.
        h.async.elapse(const Duration(seconds: 30));
        expect(h.meta.status, SyncStatus.SYNC_STATUS_ERROR);

        // The gate reopened: the next move is written immediately, and
        // reuses the version that never landed.
        h.submit('d');
        expect(h.writer.calls.last.version, 1);
        expect(h.meta.status, SyncStatus.SYNC_STATUS_PENDING);
        expect(h.meta.errorCode, 0);
      });
    });

    test('error code and silent flag come from the failed entry', () {
      run((h) {
        h.submit('a', reportErrors: false);
        h.fail(0, PermissionError());
        expect(
          h.meta.errorCode,
          CommonSubmitBlocState_ErrorCode.permissionDenied.value,
        );
        expect(h.meta.silentError, isTrue);
      });
    });

    test('a writer that throws synchronously still reopens the gate', () {
      run((h) {
        h.writer.throwSynchronously = true;
        h.submit('a');
        expect(h.meta.status, SyncStatus.SYNC_STATUS_ERROR);
        expect(h.meta.pending, isEmpty);

        h.writer.throwSynchronously = false;
        h.submit('b');
        expect(h.writer.calls.single.version, 1);
      });
    });

    test('an echo that beats the write acknowledgement', () {
      run((h) {
        h.submit('a');
        h.submit('b');
        h.echo(1); // echo first...
        expect(h.meta.pending.map((p) => p.version), [2]);
        h.succeed(0); // ...then the ack: drains v2
        expect(h.writer.calls.map((c) => c.version), [1, 2]);
        expect(h.meta.status, SyncStatus.SYNC_STATUS_PENDING);
      });
    });

    // Real async: Bloc.close() never completes inside fakeAsync (bloc 9).
    test('closing with a write in flight is safe', () async {
      final writer = FakeWriter();
      final bloc = TestOptimisticBloc(
        appReplay: ValueCubit(
          TestReplayState(gameType: 'a', game: TestGame())..freeze(),
        ),
        siteReplay: ValueCubit(SiteReplayBlocState()..freeze()),
        allowedEmails: ValueCubit(
          AllowedEmailsBlocState(
            emails: {me: AllowedEmailsBlocState_UserInfo(userId: myId)}.entries,
          )..freeze(),
        ),
        auth: ValueCubit(AuthBlocState(email: me)..freeze()),
        writer: writer,
        adapters: {'a': TestAdapter()},
      );
      await pumpEventQueue();
      bloc.submit(TestGameEvent(append: 'a'));
      await pumpEventQueue();
      expect(writer.calls, hasLength(1));

      await bloc.close();
      expect(bloc.isClosed, isTrue);
      // The write settling after close must not add to a closed bloc.
      writer.calls.single.fail();
      await pumpEventQueue();
    });
  });

  group('echo reconciliation', () {
    test('a foreign event at our version is a conflict', () {
      run((h) {
        h.submit('a');
        h.succeed(0);
        h.foreign(1, 'z');

        expect(h.meta.status, SyncStatus.SYNC_STATUS_CONFLICT);
        expect(h.meta.pending, isEmpty);
        expect(h.meta.rollbackSeq, 1);
        expect(h.text, 'z'); // the server wins

        h.async.elapse(const Duration(seconds: 4));
        expect(h.meta.status, SyncStatus.SYNC_STATUS_SYNCED);
        expect(h.meta.rollbackSeq, 1); // decay is not another rollback
      });
    });

    test('a conflict mid-queue keeps what was confirmed', () {
      run((h) {
        h.submit('a');
        h.submit('b');
        h.succeed(0);
        h.succeed(1);
        h.echo(1);
        h.foreign(2, 'z');

        expect(h.meta.status, SyncStatus.SYNC_STATUS_CONFLICT);
        expect(h.meta.pending, isEmpty);
        expect(h.text, 'az');
      });
    });

    test('a hole below the replayed version is a conflict', () {
      run((h) {
        h.submit('a');
        h.succeed(0);
        // The replay bloc skipped v1 (gap timeout) and moved on to v2.
        h.foreign(2, 'z');
        expect(h.meta.status, SyncStatus.SYNC_STATUS_CONFLICT);
        expect(h.meta.pending, isEmpty);
      });
    });

    test('a newer decay supersedes an older one', () {
      run((h) {
        h.submit('a');
        h.foreign(1, 'z'); // conflict #1 at t=0
        h.async.elapse(const Duration(seconds: 3));
        h.submit('b');
        h.foreign(2, 'y'); // conflict #2 at t=3
        expect(h.meta.rollbackSeq, 2);
        h.async.elapse(const Duration(seconds: 2)); // t=5: #1 would decay
        expect(h.meta.status, SyncStatus.SYNC_STATUS_CONFLICT);
        h.async.elapse(const Duration(seconds: 2)); // t=7: #2 decays
        expect(h.meta.status, SyncStatus.SYNC_STATUS_SYNCED);
      });
    });
  });

  group('pending timeout', () {
    test('no echo in time: roll back, reconnect, decay after 4 s', () {
      run((h) {
        h.submit('a');
        h.succeed(0);
        h.async.elapse(const Duration(seconds: 14));
        expect(h.meta.status, SyncStatus.SYNC_STATUS_PENDING);

        h.async.elapse(const Duration(seconds: 1));
        expect(h.meta.status, SyncStatus.SYNC_STATUS_TIMED_OUT);
        expect(h.meta.pending, isEmpty);
        expect(h.text, '');
        expect(h.meta.rollbackSeq, 1);
        expect(h.writer.reconnects, 1);

        h.async.elapse(const Duration(seconds: 4));
        expect(h.meta.status, SyncStatus.SYNC_STATUS_SYNCED);
      });
    });

    test('only echoes outstanding: floor advances, gate stays open', () {
      run((h) {
        h.submit('a');
        h.submit('b');
        h.succeed(0);
        h.succeed(1);
        h.async.elapse(const Duration(seconds: 15));
        expect(h.meta.status, SyncStatus.SYNC_STATUS_TIMED_OUT);

        // v1 and v2 are in storage; the next move must not reuse them.
        h.submit('c');
        expect(h.writer.calls.map((c) => c.version), [1, 2, 3]);
      });
    });

    test('unwritten entries do not raise the floor', () {
      run((h) {
        h.submit('a');
        h.submit('b');
        h.succeed(0); // v1 written, v2 now in flight
        h.async.elapse(const Duration(seconds: 15));
        h.fail(1); // the abandoned v2 never landed
        h.submit('c');
        // Floor is v1 (written), not v2.
        expect(h.writer.calls.last.version, 2);
      });
    });

    test('an abandoned in-flight write does not raise the floor', () {
      run((h) {
        h.submit('a'); // v1 in flight
        h.async.elapse(const Duration(seconds: 15));
        h.submit('b'); // numbered as if v1 never lands
        expect(h.meta.pending.single.version, 1);
        expect(h.writer.calls, hasLength(1)); // gate held
      });
    });

    test(
      'moves queued behind an abandoned write that fails keep its version',
      () {
        run((h) {
          h.submit('a'); // v1 in flight
          h.async.elapse(const Duration(seconds: 15));
          h.submit('b'); // v1, queued behind the held gate
          h.fail(0); // never landed
          expect(h.writer.calls.map((c) => c.version), [1, 1]); // no hole
        });
      },
    );

    test('an abandoned write that lands moves queued moves past it', () {
      run((h) {
        h.submit('a'); // v1 in flight
        h.async.elapse(const Duration(seconds: 15));
        expect(h.meta.status, SyncStatus.SYNC_STATUS_TIMED_OUT);

        h.submit('b'); // v1, queued
        h.submit('c'); // v2, queued
        expect(h.writer.calls, hasLength(1)); // gate held

        h.succeed(0); // v1 landed after all
        expect(h.meta.pending.map((p) => p.version), [2, 3]);
        expect(h.writer.calls.map((c) => c.version), [1, 2]);
        // Re-encoded under the new version.
        final written = SiteEvent.fromBuffer(
          base64Decode(h.writer.calls[1].encoded),
        );
        expect(written.version, 2);
        expect(h.meta.pending.first.encoded, h.writer.calls[1].encoded);
        // Still predicted on top.
        expect(h.text, 'bc');

        // Its echo is adopted as authoritative.
        h.echo(1);
        expect(h.meta.status, SyncStatus.SYNC_STATUS_PENDING);
        expect(h.text, 'abc');
        h.succeed(1);
        h.echo(2);
        h.succeed(2);
        h.echo(3);
        expect(h.meta.status, SyncStatus.SYNC_STATUS_SYNCED);
        expect(h.meta.rollbackSeq, 1); // only the timeout
      });
    });

    test('an abandoned write whose echo beats its ack', () {
      run((h) {
        h.submit('a'); // v1 in flight
        h.async.elapse(const Duration(seconds: 15));
        h.submit('b'); // v1, queued

        h.echo(1); // our abandoned v1 landed: not a conflict with b
        expect(h.meta.rollbackSeq, 1);
        expect(h.meta.status, SyncStatus.SYNC_STATUS_PENDING);
        expect(h.meta.pending.single.version, 2);
        expect(h.writer.calls.map((c) => c.version), [1, 2]); // gate reopened
        expect(h.text, 'ab');

        h.succeed(0); // the late ack is ignored
        expect(h.writer.calls, hasLength(2));
      });
    });

    test('an abandoned write that loses to another event moves past it', () {
      run((h) {
        h.submit('a'); // v1 in flight
        h.async.elapse(const Duration(seconds: 15));
        h.submit('b'); // v1, queued
        h.writer.stored[1] = 'someone else';
        h.fail(0); // read-back finds v1 taken
        expect(h.meta.pending.single.version, 2);
        expect(h.writer.calls.map((c) => c.version), [1, 2]);
      });
    });

    test('a wedged abandoned write is given up on after the cap', () {
      run((h) {
        h.submit('a'); // v1 in flight, never settles
        h.async.elapse(const Duration(seconds: 15));
        h.submit('b');
        expect(h.writer.calls, hasLength(1));

        h.async.elapse(const Duration(seconds: 9));
        expect(h.writer.calls, hasLength(1));
        h.async.elapse(const Duration(seconds: 1)); // cap reached
        // Unknown outcome: b keeps v1. If a lands late, b is rejected (a
        // conflict) rather than a hole being left.
        expect(h.writer.calls.map((c) => c.version), [1, 1]);

        // A late settlement of the released write is ignored.
        h.writer.calls[0].succeed();
        h.settle();
        expect(h.writer.calls, hasLength(2));
      });
    });

    test('a write rejected because its version is taken is a conflict', () {
      run((h) {
        h.submit('a');
        h.submit('b');
        h.writer.stored[1] = 'someone else';
        h.fail(0, PermissionError()); // how Firestore reports it
        expect(h.meta.status, SyncStatus.SYNC_STATUS_CONFLICT);
        expect(h.meta.errorCode, 0);
        expect(h.meta.pending, isEmpty);
        expect(h.writer.calls, hasLength(1)); // b never written

        h.async.elapse(const Duration(seconds: 4));
        expect(h.meta.status, SyncStatus.SYNC_STATUS_SYNCED);

        // v1 exists, so the next move goes past it.
        h.submit('c');
        expect(h.writer.calls.last.version, 2);
      });
    });

    test('a write that failed but actually landed counts as written', () {
      run((h) {
        h.submit('a');
        h.submit('b');
        h.writer.stored[1] = h.writer.calls[0].encoded;
        h.fail(0); // e.g. the response was lost after the commit
        expect(h.meta.status, SyncStatus.SYNC_STATUS_PENDING);
        expect(h.meta.rollbackSeq, 0);
        expect(h.meta.pending.first.written, isTrue);
        expect(h.writer.calls.map((c) => c.version), [1, 2]);
        h.echo(1);
        expect(h.text, 'ab');
      });
    });

    test('a failed read-back is an ordinary error', () {
      run((h) {
        h.submit('a');
        h.writer.readFails = true;
        h.fail(0);
        expect(h.meta.status, SyncStatus.SYNC_STATUS_ERROR);
      });
    });

    test('a stale timer is ignored after a new submit re-arms it', () {
      run((h) {
        h.submit('a');
        h.async.elapse(const Duration(seconds: 10));
        h.submit('b'); // re-arms: the first timer is now stale
        h.async.elapse(const Duration(seconds: 6)); // t=16
        expect(h.meta.status, SyncStatus.SYNC_STATUS_PENDING);
        h.async.elapse(const Duration(seconds: 9)); // t=25
        expect(h.meta.status, SyncStatus.SYNC_STATUS_TIMED_OUT);
      });
    });

    test('the timer is cancelled once everything is confirmed', () {
      run((h) {
        h.submit('a');
        h.succeed(0);
        h.echo(1);
        h.async.elapse(const Duration(minutes: 1));
        expect(h.meta.status, SyncStatus.SYNC_STATUS_SYNCED);
        expect(h.meta.rollbackSeq, 0);
        expect(h.writer.reconnects, 0);
      });
    });
  });

  group('version allocation', () {
    test('after a gap (site ahead of app) the prediction has no error', () {
      run((h) {
        h.foreign(1, 'o');
        h.siteReplay.set(
          SiteReplayBlocState(
            events: {for (var v = 1; v <= 3; v++) v: 'site$v'}.entries,
          )..freeze(),
        );
        h.settle();

        h.submit('m');
        expect(h.meta.pending.single.version, 4);
        expect(h.text, 'om');
        expect(h.meta.status, SyncStatus.SYNC_STATUS_PENDING);
        expect(h.meta.rejectedSeq, 0);
      });
    });

    test('a version another listener has seen is not reused', () {
      run((h) {
        h.foreign(1, 'o');
        h.writer.known = 5; // e.g. the wire carried v5, no replay has it yet
        h.submit('m');
        expect(h.meta.pending.single.version, 6);
        h.writer.known = 0;
        h.submit('n');
        expect(h.meta.pending.last.version, 7, reason: 'pending still counts');
      });
    });

    test('pending entries are counted', () {
      run((h) {
        h.submit('a');
        h.submit('b');
        expect(h.meta.pending.map((p) => p.version), [1, 2]);
      });
    });
  });

  group('rejection', () {
    void expectRejected(Harness h, {int seq = 1}) {
      expect(h.meta.rejectedSeq, seq);
      expect(h.meta.pending, isEmpty);
      expect(h.writer.calls, isEmpty);
      expect(h.meta.localApplySeq, 0);
    }

    test('no adapter (no game selected)', () {
      run((h) {
        h.appReplay.set(TestReplayState()..freeze());
        h.settle();
        expect(h.effective, isNull);
        h.submit('a');
        expectRejected(h);
      });
    });

    test('no effective state yet', () {
      run((h) {
        h.appReplay.set(TestReplayState(gameType: 'a')..freeze());
        h.settle();
        h.submit('a');
        expectRejected(h);
      });
    });

    test('local email not in the member list', () {
      run((h) {
        h.auth.set(AuthBlocState(email: 'stranger@example.com')..freeze());
        h.settle();
        h.submit('a');
        expectRejected(h);
      });
    });

    test('signed out', () {
      run((h) {
        h.auth.set(AuthBlocState()..freeze());
        h.submit('a');
        expectRejected(h);
      });
    });

    test('the handler rejects the event', () {
      run((h) {
        h.submit('a', reject: true);
        expectRejected(h);
        h.submit('a', reject: true);
        expectRejected(h, seq: 2);
        expect(h.text, '');
      });
    });
  });

  group('game changes', () {
    test('an adapter change with entries pending purges and rolls back', () {
      run((h) {
        h.submit('a');
        expect(h.text, 'a');
        h.appReplay.set(
          TestReplayState(
            gameType: 'b',
            game: TestGame(text: 'new'),
          )..freeze(),
        );
        h.settle();
        expect(h.meta.status, SyncStatus.SYNC_STATUS_CONFLICT);
        expect(h.meta.pending, isEmpty);
        expect(h.text, 'new');
      });
    });

    test('an adapter change with nothing pending is quiet', () {
      run((h) {
        h.appReplay.set(
          TestReplayState(gameType: 'b', game: TestGame())..freeze(),
        );
        h.settle();
        expect(h.meta.status, SyncStatus.SYNC_STATUS_SYNCED);
        expect(h.meta.rollbackSeq, 0);
      });
    });
  });

  group('emission', () {
    test('meta-only changes reuse the same frozen effective instance', () {
      run((h) {
        h.submit('a');
        final predicted = h.effective;
        expect(predicted!.isFrozen, isTrue);

        h.succeed(0); // written = true
        expect(h.meta.pending.single.written, isTrue);
        expect(identical(h.effective, predicted), isTrue);

        // A site replay emission changes nothing about the game.
        h.siteReplay.set(SiteReplayBlocState(name: 'renamed')..freeze());
        h.settle();
        expect(identical(h.effective, predicted), isTrue);

        // So does a second submit that is rejected.
        h.submit('x', reject: true);
        expect(identical(h.effective, predicted), isTrue);
      });
    });

    test('with nothing pending, effective is the authoritative substate', () {
      run((h) {
        h.foreign(1, 'o');
        expect(identical(h.effective, h.appReplay.state.game), isTrue);
      });
    });

    test('no emission when nothing changed', () {
      run((h) {
        final states = <TestOptimisticState>[];
        final sub = h.bloc.stream.listen(states.add);
        h.siteReplay.set(SiteReplayBlocState(name: 'x')..freeze());
        h.settle();
        expect(states, isEmpty);
        sub.cancel();
      });
    });
  });
}
