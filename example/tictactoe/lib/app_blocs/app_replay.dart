// Copyright (c) 2025 bjorge

import 'dart:convert';

import 'package:tictactoe/app_blocs/app_replay_bloc.dart';
import 'package:hyttahub/proto/site_events.pb.dart';
import 'package:hyttahub/utilities/app_wrapper_util.dart';

AppReplayBlocState appReplay(
  AppReplayBlocState appBlocState,
  Map<int, String> base64Events,
) {
  final lastVersion = appBlocState.lastVersion;

  final eventKeys =
      base64Events.keys.where((key) => key > lastVersion).toList()..sort();

  if (eventKeys.isEmpty) {
    return appBlocState;
  }

  final replay = appBlocState.deepCopy();
  // ensureGame, not the plain getter: an unset message field reads as a
  // shared read-only default.
  final game = replay.ensureGame();

  // Initialize board if empty
  if (game.board.isEmpty) {
    game.board.addAll(List.filled(9, 0));
    game.turn = 1; // X always starts
    game.winner = 0;
    game.status = GameStatus.notStarted;
    game.vsBot = false;
  }

  replay.events.addAll(base64Events);

  for (int i = 0; i < eventKeys.length; i++) {
    final eventVersion = eventKeys[i];
    final base64Event = base64Events[eventVersion];
    final event = SiteEvent.fromBuffer(base64Decode(base64Event!));

    if (event.hasAppEvent()) {
      final appEvent = unpackAppEventWrapper(event.appEvent, AppEvent.create);

      if (appEvent.hasStartGame()) {
        game.status = GameStatus.playing;
        game.vsBot = appEvent.startGame.vsBot;
        game.gameCount = 1;

        _updatePlayerAssignments(replay, event.author);
      } else if (appEvent.hasPlayAgain()) {
        game.board.fillRange(0, 9, 0);
        game.turn = 1;
        game.winner = 0;
        game.status = GameStatus.playing;
        game.gameCount++;
        game.wonByTimeout = false;
        game.clearTimeoutWaitedMs();
        // vsBot and player IDs are preserved
      } else {
        // Rejected events are no-ops.
        tictactoeHandleEvent(game, appEvent, event.author);
      }
    } else {
      // Handle SiteEvents for member tracking
      if (event.hasNewSite()) {
        replay.activeMemberIds[event.version] = true;
      } else if (event.hasAddMember()) {
        replay.activeMemberIds[event.version] = true;
      } else if (event.hasRemoveMember()) {
        replay.activeMemberIds.remove(event.removeMember.memberId);
      } else if (event.hasLeaveSite()) {
        replay.activeMemberIds.remove(event.leaveSite.memberId);
      } else if (event.hasRestoreMember()) {
        replay.activeMemberIds[event.restoreMember.memberId] = true;
      } else if (event.hasUpdateMember()) {
        replay.activeMemberIds[event.updateMember.memberId] = true;
      }

      // Keep player assignments in step with membership, before the game
      // starts (the StartGame author is not known yet) and during it.
      _updatePlayerAssignments(replay, 0);
    }
  }

  return replay;
}

/// Applies one in-game event to [game] on behalf of site member [author],
/// returning whether it was accepted. A rejected event leaves [game]
/// unchanged.
///
/// Pure and synchronous: the replay uses it for the authoritative state and
/// the optimistic bloc for predictions, so both always agree. Handles
/// [AppEvent.move] and [AppEvent.claimTimeoutWin]; game setup events
/// (StartGame, PlayAgain) need site membership and stay in [appReplay].
bool tictactoeHandleEvent(TicTacToeGame game, AppEvent event, int author) {
  if (event.hasMove()) return _handleMove(game, event.move, author);
  if (event.hasClaimTimeoutWin()) {
    return _handleClaimTimeoutWin(game, event.claimTimeoutWin, author);
  }
  return false;
}

bool _handleMove(TicTacToeGame game, AppEvent_Move move, int author) {
  if (game.status != GameStatus.playing || game.winner != 0) return false;
  if (move.x < 0 || move.x > 2 || move.y < 0 || move.y > 2) return false;
  final index = move.y * 3 + move.x;
  if (game.board.length != 9 || game.board[index] != 0) return false;
  if (move.player != game.turn) return false;

  // Does the author match the expected player ID for this move?
  // X must be xPlayerId; O must be oPlayerId, unless O is the bot, whose moves
  // the human's client submits under the human's member ID.
  final isValidAuthor = switch (move.player) {
    1 => author == game.xPlayerId,
    2 => game.vsBot || author == game.oPlayerId,
    _ => false,
  };
  if (!isValidAuthor) return false;

  game.board[index] = move.player;
  game.turn = move.player == 1 ? 2 : 1;
  _checkWinner(game);
  return true;
}

bool _handleClaimTimeoutWin(
  TicTacToeGame game,
  AppEvent_ClaimTimeoutWin claim,
  int author,
) {
  if (game.status != GameStatus.playing || game.winner != 0) return false;
  // There is no one to wait on against the bot, or when one member plays
  // both sides.
  if (game.vsBot || game.xPlayerId == game.oPlayerId) return false;

  // Only the player who is not on turn may claim.
  final waitingPlayer = game.turn == 1 ? 2 : 1;
  final waitingId = waitingPlayer == 1 ? game.xPlayerId : game.oPlayerId;
  if (author != waitingId) return false;

  game.winner = waitingPlayer;
  game.status = GameStatus.gameOver;
  game.wonByTimeout = true;
  game.timeoutWaitedMs = claim.waitedMs;
  return true;
}

void _updatePlayerAssignments(AppReplayBlocState state, int authorId) {
  final game = state.ensureGame();
  if (game.vsBot) {
    if (authorId != 0) {
      game.xPlayerId = authorId;
    }
    game.oPlayerId = 0; // Bot
  } else {
    final memberIds = state.activeMemberIds.keys.toList()..sort();
    if (memberIds.isNotEmpty) {
      game.xPlayerId = memberIds[0];
      game.oPlayerId = memberIds.length > 1 ? memberIds[1] : memberIds[0];
    }
  }
}

void _checkWinner(TicTacToeGame game) {
  final board = game.board;
  final wins = [
    [0, 1, 2], [3, 4, 5], [6, 7, 8], // rows
    [0, 3, 6], [1, 4, 7], [2, 5, 8], // cols
    [0, 4, 8], [2, 4, 6], // diags
  ];

  for (var line in wins) {
    final a = board[line[0]];
    final b = board[line[1]];
    final c = board[line[2]];

    if (a != 0 && a == b && a == c) {
      game.winner = a;
      game.status = GameStatus.gameOver;
      return;
    }
  }

  if (!board.contains(0)) {
    game.winner = 3; // Draw
    game.status = GameStatus.gameOver;
  }
}
