// Copyright (c) 2026 bjorge

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hyttahub/auth_bloc/auth_bloc.dart';
import 'package:hyttahub/common_blocs/allowed_emails_bloc.dart';
import 'package:hyttahub/common_blocs/inactivity_timer_bloc.dart';
import 'package:hyttahub/hyttahub_options.dart';
import 'package:hyttahub/proto/hyttahub_implementation.pb.dart';
import 'package:hyttahub/site_blocs/site_replay_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tictactoe/app_blocs/app_optimistic_bloc.dart';
import 'package:tictactoe/app_blocs/app_replay_bloc.dart';

/// Debug switch for short turn timer durations (5 s idle, 5 s countdown,
/// 10 s extension). Not persisted.
class TurnTimerDebugCubit extends Cubit<bool> {
  TurnTimerDebugCubit() : super(false);

  void toggle() => emit(!state);
}

/// TicTacToe's turn rules for the inactivity timer.
///
/// The timer runs only in a two-player game on a shared backend: never
/// against the bot, never when one member plays both sides, never for a
/// spectator, and never on local or in-memory storage where both players
/// share a device. A new [siteLastVersion] or [pendingCount] restarts it, so
/// a local move resets the clock before its echo arrives.
InactivityTimerInput turnTimerInput({
  required TicTacToeGame? game,
  required int? myMemberId,
  required int siteLastVersion,
  required int pendingCount,
  required bool sharedBackend,
  required bool fastDebug,
}) {
  if (game == null ||
      myMemberId == null ||
      !sharedBackend ||
      game.status != GameStatus.playing ||
      game.vsBot ||
      game.xPlayerId == game.oPlayerId ||
      (myMemberId != game.xPlayerId && myMemberId != game.oPlayerId)) {
    return InactivityTimerInput(active: false);
  }

  final onTurnId = game.turn == 1 ? game.xPlayerId : game.oPlayerId;
  return InactivityTimerInput(
    active: true,
    token: '$siteLastVersion:$pendingCount:${game.turn}:$onTurnId',
    waitingOnOther: onTurnId != myMemberId,
    // The opening move shows the full countdown at once.
    showFull: game.board.every((cell) => cell == 0),
    idleMs: fastDebug ? 5000 : 0,
    countdownMs: fastDebug ? 5000 : 0,
    extensionMs: fastDebug ? 10000 : 0,
  );
}

/// Builds TicTacToe's [InactivityTimerBinder] for `OptimisticReplayScope`.
///
/// Reads the authoritative game (the timer follows confirmed turns), the
/// optimistic bloc's pending count, and the debug switch.
InactivityTimerBinder createTurnTimerBinder(
  BuildContext context,
  InactivityTimerBloc timer,
) {
  final appReplay = context.read<AppReplayBloc>();
  final siteReplay = context.read<SiteReplayBloc>();
  final optimistic = context.read<AppOptimisticBloc>();
  final allowedEmails = context.read<SiteAllowedEmailsBloc>();
  final auth = context.read<AuthBloc>();
  final debug = context.read<TurnTimerDebugCubit>();

  return StreamInactivityTimerBinder(
    timer: timer,
    triggers: [
      appReplay.stream,
      siteReplay.stream,
      optimistic.metaStream.map((m) => m.pending.length).distinct(),
      allowedEmails.stream,
      auth.stream,
      debug.stream,
    ],
    compute: () {
      final appState = appReplay.state;
      return turnTimerInput(
        game:
            appState.hasGame() && appState.game.board.isNotEmpty
                ? appState.game
                : null,
        myMemberId: optimistic.localMemberId(),
        siteLastVersion: siteReplay.state.lastVersion,
        pendingCount: optimistic.meta.pending.length,
        sharedBackend:
            HyttaHubOptions.implementation?.storage == StorageEnum.cloud,
        fastDebug: debug.state,
      );
    },
  );
}
