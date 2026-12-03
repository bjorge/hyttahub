// Copyright (c) 2026 bjorge

import 'dart:convert';

import 'package:fixnum/fixnum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hyttahub/proto/site_events.pb.dart';
import 'package:hyttahub/utilities/app_wrapper_util.dart';
import 'package:tictactoe/app_blocs/app_optimistic_bloc.dart';
import 'package:tictactoe/app_blocs/app_replay.dart';
import 'package:tictactoe/app_blocs/app_replay_bloc.dart';
import 'package:tictactoe/app_blocs/turn_timer_binder.dart';

const x = 1; // member IDs
const o = 2;

TicTacToeGame playing({bool vsBot = false, int xId = x, int oId = o}) =>
    TicTacToeGame(
      board: List.filled(9, 0),
      turn: 1,
      status: GameStatus.playing,
      vsBot: vsBot,
      xPlayerId: xId,
      oPlayerId: vsBot ? 0 : oId,
    );

AppEvent move(int cell, int player) =>
    AppEvent(move: AppEvent_Move(x: cell % 3, y: cell ~/ 3, player: player));

AppEvent claim([int ms = 61000]) =>
    AppEvent(claimTimeoutWin: AppEvent_ClaimTimeoutWin(waitedMs: Int64(ms)));

/// Applies [event] and asserts it was rejected without touching the game.
void expectRejected(TicTacToeGame game, AppEvent event, int author) {
  final before = game.deepCopy();
  expect(tictactoeHandleEvent(game, event, author), isFalse);
  expect(game, before);
}

String encode(int version, int author, {AppEvent? app, SiteEvent? site}) {
  final event = site ?? SiteEvent();
  event
    ..version = version
    ..author = author;
  if (app != null) {
    event.appEvent = packAppEventWrapper(app.writeToBuffer());
  }
  return base64Encode(event.writeToBuffer());
}

void main() {
  group('tictactoeHandleEvent: moves', () {
    test('accepts a legal move and passes the turn', () {
      final game = playing();
      expect(tictactoeHandleEvent(game, move(4, 1), x), isTrue);
      expect(game.board[4], 1);
      expect(game.turn, 2);
    });

    test('rejects an occupied cell', () {
      final game = playing();
      tictactoeHandleEvent(game, move(4, 1), x);
      expectRejected(game, move(4, 2), o);
    });

    test('rejects a move out of turn', () {
      final game = playing();
      expectRejected(game, move(0, 2), o);
      tictactoeHandleEvent(game, move(4, 1), x);
      expectRejected(game, move(0, 1), x); // X again
    });

    test('rejects the wrong author', () {
      final game = playing();
      expectRejected(game, move(0, 1), o);
      expectRejected(game, move(0, 1), 99);
    });

    test('rejects off-board coordinates', () {
      final game = playing();
      expectRejected(
        game,
        AppEvent(move: AppEvent_Move(x: 3, y: 0, player: 1)),
        x,
      );
    });

    test('rejects moves before the game starts and after it ends', () {
      final notStarted = playing()..status = GameStatus.notStarted;
      expectRejected(notStarted, move(0, 1), x);

      final game = playing();
      for (final (cell, player, author) in [
        (0, 1, x), (3, 2, o), (1, 1, x), (4, 2, o), (2, 1, x), // X wins
      ]) {
        expect(tictactoeHandleEvent(game, move(cell, player), author), isTrue);
      }
      expect(game.status, GameStatus.gameOver);
      expect(game.winner, 1);
      expectRejected(game, move(8, 2), o);
    });

    test('vs bot: O moves are accepted from the human client', () {
      final game = playing(vsBot: true);
      tictactoeHandleEvent(game, move(0, 1), x);
      expect(tictactoeHandleEvent(game, move(4, 2), x), isTrue);
    });

    test('one member playing both sides moves for both', () {
      final game = playing(oId: x);
      expect(tictactoeHandleEvent(game, move(0, 1), x), isTrue);
      expect(tictactoeHandleEvent(game, move(4, 2), x), isTrue);
    });

    test('ignores setup events', () {
      expectRejected(playing(), AppEvent(playAgain: AppEvent_PlayAgain()), x);
    });
  });

  group('tictactoeHandleEvent: ClaimTimeoutWin', () {
    test('the waiting player wins on time', () {
      final game = playing(); // X to move, O waits
      expect(tictactoeHandleEvent(game, claim(65000), o), isTrue);
      expect(game.status, GameStatus.gameOver);
      expect(game.winner, 2);
      expect(game.wonByTimeout, isTrue);
      expect(game.timeoutWaitedMs.toInt(), 65000);
    });

    test('the player on turn cannot claim', () {
      expectRejected(playing(), claim(), x);
    });

    test('a non-player cannot claim', () {
      expectRejected(playing(), claim(), 99);
    });

    test('no claim against the bot or against yourself', () {
      expectRejected(playing(vsBot: true), claim(), x);
      expectRejected(playing(oId: x), claim(), x);
    });

    test('no claim once the game is over', () {
      final game = playing();
      tictactoeHandleEvent(game, claim(), o);
      expectRejected(game, claim(), o);
    });
  });

  group('appReplay', () {
    test('a two-player game: setup, moves, claim, play again', () {
      final state = appReplay(AppReplayBlocState(), {
        1: encode(1, x, site: SiteEvent(newSite: SiteEvent_NewSite())),
        2: encode(2, x, site: SiteEvent(addMember: SiteEvent_AddMember())),
        3: encode(3, x, app: AppEvent(startGame: AppEvent_StartGame())),
        4: encode(4, x, app: move(4, 1)),
        5: encode(5, x, app: move(0, 1)), // out of turn: ignored
        6: encode(6, o, app: claim()), // O is on turn: ignored
      });
      final game = state.game;
      // NewSite is member 1, AddMember member 2.
      expect(game.xPlayerId, 1);
      expect(game.oPlayerId, 2);
      expect(game.board[4], 1);
      expect(game.board[0], 0);
      expect(game.status, GameStatus.playing);

      final claimed = appReplay(state, {7: encode(7, x, app: claim())});
      expect(claimed.game.wonByTimeout, isTrue);
      expect(claimed.game.winner, 1); // X waited on O

      final again = appReplay(claimed, {
        8: encode(8, x, app: AppEvent(playAgain: AppEvent_PlayAgain())),
      });
      expect(again.game.status, GameStatus.playing);
      expect(again.game.wonByTimeout, isFalse);
      expect(again.game.hasTimeoutWaitedMs(), isFalse);
      expect(again.game.board, List.filled(9, 0));
      expect(again.game.gameCount, 2);
    });
  });

  group('TicTacToeAdapter', () {
    const adapter = TicTacToeAdapter();

    test('predicts with the replay handler, without mutating the base', () {
      final base = playing()..freeze();
      final next = adapter.predict(base, move(4, 1), x);
      expect(next!.board[4], 1);
      expect(base.board[4], 0);
    });

    test('a rejected event predicts null', () {
      expect(adapter.predict(playing()..freeze(), move(4, 2), o), isNull);
    });

    test('moves are optimistic, claims wait for the echo', () {
      expect(adapter.policy(move(0, 1)), PredictionPolicy.optimistic);
      expect(adapter.policy(claim()), PredictionPolicy.awaitEcho);
    });

    test('no game until the board is initialised', () {
      expect(adapter.select(AppReplayBlocState()), isNull);
      final state = AppReplayBlocState(game: playing());
      expect(adapter.select(state), same(state.game));
    });
  });

  group('turnTimerInput', () {
    InactivityTimerInput input(
      TicTacToeGame? game, {
      int? me = x,
      bool shared = true,
      bool fast = false,
      int pending = 0,
    }) => turnTimerInput(
      game: game,
      myMemberId: me,
      siteLastVersion: 10,
      pendingCount: pending,
      sharedBackend: shared,
      fastDebug: fast,
    );

    test('active for both players of a two-player game', () {
      final game = playing()..board[0] = 1; // not the opening move
      final mover = input(game, me: x);
      expect(mover.active, isTrue);
      expect(mover.waitingOnOther, isFalse);
      expect(mover.showFull, isFalse);
      final waiter = input(game, me: o);
      expect(waiter.active, isTrue);
      expect(waiter.waitingOnOther, isTrue);
      expect(waiter.token, mover.token);
    });

    test('inactive where there is no one to wait on', () {
      expect(input(null).active, isFalse);
      expect(input(playing(), me: null).active, isFalse);
      expect(input(playing(), me: 99).active, isFalse); // spectator
      expect(input(playing(vsBot: true)).active, isFalse);
      expect(input(playing(oId: x)).active, isFalse);
      expect(input(playing(), shared: false).active, isFalse);
      expect(input(playing()..status = GameStatus.gameOver).active, isFalse);
    });

    test('a local move or a new turn changes the token', () {
      final game = playing();
      final base = input(game).token;
      expect(input(game, pending: 1).token, isNot(base));
      expect(input(game.deepCopy()..turn = 2).token, isNot(base));
    });

    test('the opening move shows the full countdown', () {
      expect(input(playing()).showFull, isTrue);
    });

    test('fast debug durations', () {
      final fast = input(playing(), fast: true);
      expect(
        [fast.idleMs, fast.countdownMs, fast.extensionMs],
        [5000, 5000, 10000],
      );
      final normal = input(playing());
      expect(
        [normal.idleMs, normal.countdownMs, normal.extensionMs],
        [0, 0, 0],
      );
    });
  });
}
