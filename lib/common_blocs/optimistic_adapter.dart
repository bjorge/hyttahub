// Copyright (c) 2026 bjorge

import 'package:hyttahub/proto/optimistic_replay.pb.dart';
import 'package:protobuf/protobuf.dart';

/// How a submitted event is shown before the server confirms it.
enum PredictionPolicy {
  /// Folded into the effective state immediately.
  optimistic,

  /// Validated by [OptimisticAdapter.predict], but only shown once its echo
  /// arrives from the server.
  awaitEcho,
}

/// Type-erased view of an [OptimisticAdapter], so one bloc can hold adapters
/// for several games with different state and event types.
///
/// Do not implement directly; extend [OptimisticAdapter].
abstract class ErasedOptimisticAdapter {
  const ErasedOptimisticAdapter();

  GeneratedMessage? selectErased(GeneratedMessage replayState);
  GeneratedMessage decodeEventErased(List<int> bytes);
  List<int> encodeAppEventErased(GeneratedMessage event);
  GeneratedMessage? predictErased(
    GeneratedMessage base,
    GeneratedMessage event,
    int author,
  );
  PredictionPolicy policyErased(GeneratedMessage event);
}

/// The game rules [BaseOptimisticBloc] needs to predict a move.
///
/// [G] is the game's authoritative substate inside the app's replay state;
/// [E] is the game's event message. Turn rules for the inactivity timer are
/// deliberately not here: they belong to the app's binder, so the timer and
/// optimistic play can be adopted separately.
abstract class OptimisticAdapter<
  G extends GeneratedMessage,
  E extends GeneratedMessage
>
    extends ErasedOptimisticAdapter {
  const OptimisticAdapter();

  /// This game's authoritative substate, from the app's replay state. Null
  /// when the replay state holds no state for this game yet.
  G? select(GeneratedMessage replayState);

  E decodeEvent(List<int> bytes);

  /// Wraps the event into the app's SiteEvent payload (the bytes packed into
  /// `AppEventWrapper.payload`, typically the app's `AppEvent` oneof).
  List<int> encodeAppEvent(E event);

  /// Pure, synchronous prediction of [event] applied to [base] by [author].
  ///
  /// [base] is frozen: return a new message (usually `base.deepCopy()` then
  /// mutated). Must NOT check version contiguity. Returns null when the
  /// game's handler rejects the event; the submit is then dropped before a
  /// version is allocated or anything is written.
  G? predict(G base, E event, int author);

  PredictionPolicy policy(E event);

  @override
  GeneratedMessage? selectErased(GeneratedMessage replayState) =>
      select(replayState);

  @override
  GeneratedMessage decodeEventErased(List<int> bytes) => decodeEvent(bytes);

  @override
  List<int> encodeAppEventErased(GeneratedMessage event) =>
      encodeAppEvent(event as E);

  @override
  GeneratedMessage? predictErased(
    GeneratedMessage base,
    GeneratedMessage event,
    int author,
  ) => predict(base as G, event as E, author);

  @override
  PredictionPolicy policyErased(GeneratedMessage event) => policy(event as E);
}

/// UI helpers over [OptimisticSubmissionMeta].
extension OptimisticSubmissionMetaX on OptimisticSubmissionMeta {
  /// Whether any queued submission carries [tag], e.g. to lock the board
  /// while an "ending_turn" submission is in flight. Asks the whole queue,
  /// not just its head: a queued multi-move turn (drag, drag, Done) must
  /// report Done as soon as it is queued.
  bool hasPendingTag(String tag) => pending.any((p) => p.tag == tag);

  bool get hasPending => pending.isNotEmpty;

  /// Whether the last change was a rollback (error, timeout or conflict).
  bool get isRolledBack =>
      status == SyncStatus.SYNC_STATUS_ERROR ||
      status == SyncStatus.SYNC_STATUS_TIMED_OUT ||
      status == SyncStatus.SYNC_STATUS_CONFLICT;
}
