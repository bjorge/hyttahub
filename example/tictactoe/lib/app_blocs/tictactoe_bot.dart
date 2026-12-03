// Copyright (c) 2025 bjorge

import 'dart:async';

import 'package:tictactoe/app_blocs/app_optimistic_bloc.dart';
import 'package:tictactoe/app_blocs/app_replay_bloc.dart';

/// Plays O against the human in a vs-bot game.
///
/// Reads the authoritative [AppReplayBloc], so it only acts on confirmed
/// state, and submits through the [AppOptimisticBloc] like the board does:
/// one version allocator and one write queue per client. Its moves use
/// `awaitEcho`, so they appear when the server confirms them, and are signed
/// with the human's member ID (the replay accepts O moves from anyone in a
/// vs-bot game).
class TicTacToeBot {
  TicTacToeBot({required this.appReplayBloc, required this.optimisticBloc});

  final AppReplayBloc appReplayBloc;
  final AppOptimisticBloc optimisticBloc;
  final List<StreamSubscription<Object?>> _subscriptions = [];
  bool _isThinking = false;

  void start() {
    stop();
    _subscriptions.add(appReplayBloc.stream.listen((_) => _check()));
    // Also re-check when the write queue drains or rolls back. The replay
    // emits an echo before the optimistic bloc drops the confirmed entry, so
    // at that moment the queue still looks busy; and a rolled-back bot move
    // leaves the replay unchanged, so nothing else would wake the bot.
    _subscriptions.add(
      optimisticBloc.metaStream
          .map((m) => (m.rollbackSeq, m.pending.isEmpty))
          .distinct()
          .listen((_) => _check()),
    );
    // Trigger initial check in case we started mid-game
    _check();
  }

  void stop() {
    for (final s in _subscriptions) {
      s.cancel();
    }
    _subscriptions.clear();
  }

  bool _isBotTurn(TicTacToeGame game) =>
      game.status == GameStatus.playing &&
      game.vsBot &&
      game.turn == 2 &&
      game.winner == 0;

  void _check() {
    if (_isThinking || !_isBotTurn(appReplayBloc.state.game)) return;
    // Our move is already on its way; its echo will flip the turn.
    if (optimisticBloc.meta.pending.isNotEmpty) return;
    _makeMove();
  }

  Future<void> _makeMove() async {
    _isThinking = true;

    // Simulate thinking delay
    await Future.delayed(const Duration(seconds: 1));
    _isThinking = false;
    if (_subscriptions.isEmpty) return; // stopped meanwhile

    // Re-check state after delay
    final game = appReplayBloc.state.game;
    if (!_isBotTurn(game) || optimisticBloc.meta.pending.isNotEmpty) return;

    final emptyIndices = <int>[
      for (int i = 0; i < 9; i++)
        if (game.board[i] == 0) i,
    ];
    if (emptyIndices.isEmpty) return;

    // Simple random move for now
    final choice = (emptyIndices..shuffle()).first;
    optimisticBloc.submit(
      AppEvent(move: AppEvent_Move(x: choice % 3, y: choice ~/ 3, player: 2)),
      awaitEcho: true,
      reportErrors: false,
    );
  }
}
