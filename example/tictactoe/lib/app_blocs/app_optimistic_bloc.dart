// Copyright (c) 2026 bjorge

import 'package:bloc/bloc.dart';
import 'package:hyttahub/common_blocs/base_optimistic_bloc.dart';
import 'package:hyttahub/proto/allowed_emails_bloc.pb.dart';
import 'package:hyttahub/proto/auth_bloc.pb.dart';
import 'package:protobuf/protobuf.dart';
import 'package:tictactoe/app_blocs/app_replay.dart';
import 'package:tictactoe/app_blocs/app_replay_bloc.dart';
import 'package:tictactoe/proto/app_optimistic_state.pb.dart';

export 'package:hyttahub/common_blocs/base_optimistic_bloc.dart';
export 'package:tictactoe/proto/app_optimistic_state.pb.dart';

/// TicTacToe's rules for prediction: the same handler the replay uses.
class TicTacToeAdapter extends OptimisticAdapter<TicTacToeGame, AppEvent> {
  const TicTacToeAdapter();

  @override
  TicTacToeGame? select(GeneratedMessage replayState) {
    final state = replayState as AppReplayBlocState;
    // No game until the replay has initialised the board.
    return state.hasGame() && state.game.board.isNotEmpty ? state.game : null;
  }

  @override
  AppEvent decodeEvent(List<int> bytes) => AppEvent.fromBuffer(bytes);

  @override
  List<int> encodeAppEvent(AppEvent event) => event.writeToBuffer();

  @override
  TicTacToeGame? predict(TicTacToeGame base, AppEvent event, int author) {
    final next = base.deepCopy();
    return tictactoeHandleEvent(next, event, author) ? next : null;
  }

  /// Moves show at once. A claim ends the game, so it waits for the server:
  /// it may lose a race with the opponent's move.
  @override
  PredictionPolicy policy(AppEvent event) =>
      event.hasClaimTimeoutWin()
          ? PredictionPolicy.awaitEcho
          : PredictionPolicy.optimistic;
}

/// One site's optimistic submissions and the game as the board shows it.
///
/// The board renders only from this bloc's [AppOptimisticState.effective].
/// The human's moves are predicted; the bot's are submitted with
/// `awaitEcho`, so they appear when confirmed.
class AppOptimisticBloc
    extends BaseOptimisticBloc<AppOptimisticState, AppReplayBlocState> {
  AppOptimisticBloc({
    required super.siteId,
    required super.appReplay,
    required super.siteReplay,
    required StateStreamable<AllowedEmailsBlocState> super.allowedEmails,
    required StateStreamable<AuthBlocState> super.auth,
    super.writer,
  }) : super(AppOptimisticState()..freeze());

  static const adapter = TicTacToeAdapter();

  @override
  AppOptimisticState buildState(
    OptimisticSubmissionMeta meta,
    GeneratedMessage? effective,
  ) {
    final state = AppOptimisticState(meta: meta);
    if (effective != null) state.effective = effective as TicTacToeGame;
    return state;
  }

  @override
  OptimisticSubmissionMeta stateMeta(AppOptimisticState state) => state.meta;

  @override
  GeneratedMessage? stateEffective(AppOptimisticState state) =>
      state.hasEffective() ? state.effective : null;

  /// TicTacToe has one game, so one adapter, once the board exists.
  @override
  ErasedOptimisticAdapter? adapterFor(AppReplayBlocState replayState) =>
      adapter.select(replayState) == null ? null : adapter;

  @override
  Map<int, String> replayEventsMap(AppReplayBlocState replayState) =>
      replayState.events;
}
