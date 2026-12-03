import 'package:tictactoe/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fixnum/fixnum.dart';
import 'package:flutter/foundation.dart';
import 'package:tictactoe/app_blocs/app_optimistic_bloc.dart';
import 'package:tictactoe/app_blocs/app_replay_bloc.dart';
import 'package:tictactoe/app_blocs/tictactoe_bot.dart';
import 'package:tictactoe/app_blocs/turn_timer_binder.dart';
import 'package:tictactoe/routers/app_routes.dart';
import 'package:tictactoe/utilities/handle_app_bloc_errors.dart';
import 'package:go_router/go_router.dart';
import 'package:hyttahub/auth_bloc/auth_bloc.dart';
import 'package:hyttahub/common_blocs/allowed_emails_bloc.dart';
import 'package:hyttahub/common_blocs/base_submit_bloc.dart';
import 'package:hyttahub/common_widgets/inactivity_timer_banner.dart';
import 'package:hyttahub/common_widgets/sync_status_indicator.dart';
import 'package:hyttahub/hyttahub_options.dart';
import 'package:hyttahub/l10n/intl_localizations.dart';
import 'package:hyttahub/proto/allowed_emails_bloc.pb.dart';
import 'package:hyttahub/proto/common_blocs.pb.dart';
import 'package:hyttahub/proto/hyttahub_implementation.pb.dart';
import 'package:hyttahub/site_blocs/site_replay_bloc.dart';
import 'package:hyttahub/site_widgets/site_screen_settings_button.dart';
import 'package:hyttahub/common_widgets/layout.dart';

class SiteScreen extends StatefulWidget {
  const SiteScreen({super.key, required this.siteId});

  final String siteId;

  @override
  State<SiteScreen> createState() => _SiteScreenState();
}

class _SiteScreenState extends State<SiteScreen> {
  TicTacToeBot? _bot;

  @override
  void dispose() {
    _bot?.stop();
    super.dispose();
  }

  void _ensureBotRunning(BuildContext context) {
    if (_bot != null) return;

    _bot = TicTacToeBot(
      appReplayBloc: context.read<AppReplayBloc>(),
      optimisticBloc: context.read<AppOptimisticBloc>(),
    );
    _bot!.start();
  }

  @override
  Widget build(BuildContext context) {
    // Initial dummy payload for bloc creation
    final initialEvent =
        SubmitAppEvent()
          ..siteEvent = (SubmitAppEvent_SiteEvent()..version = 0)
          ..authorEmail = context.read<AuthBloc>().state.email;

    return BlocProvider<AppSubmitBloc>(
      create: (context) => AppSubmitBloc(widget.siteId, initialEvent),
      child: BlocBuilder<SiteAllowedEmailsBloc, AllowedEmailsBlocState>(
        key: Key('SiteAllowedEmailsBloc-site-screen-${widget.siteId}'),
        builder: (context, allowedEmailsState) {
          return BlocBuilder<SiteReplayBloc, SiteReplayBlocState>(
            builder: (context, siteState) {
              return Scaffold(
                appBar: AppBar(
                  leading: context.canPop() ? BackButton(onPressed: () => Navigator.of(context).pop()) : null,
                  title: const ScreenTitle(),
                  actions: [
                    SyncStatusIndicator(
                      bloc: context.read<AppOptimisticBloc>(),
                      // Sync only means something on a shared backend.
                      hidden: HyttaHubOptions.implementation?.storage !=
                          StorageEnum.cloud,
                    ),
                    SiteSettingsButton(
                      siteId: widget.siteId,
                      appOptions: [
                        if (kDebugMode)
                          SimpleDialogOption(
                            onPressed: () {
                              Navigator.of(context, rootNavigator: true).pop();
                              context.read<TurnTimerDebugCubit>().toggle();
                            },
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    AppLocalizations.of(context)!
                                        .app_fastTurnTimerOption,
                                  ),
                                ),
                                if (context.read<TurnTimerDebugCubit>().state)
                                  const Icon(Icons.check),
                              ],
                            ),
                          ),
                        SimpleDialogOption(
                          onPressed: () {
                            Navigator.of(context, rootNavigator: true).pop();
                            context.push(
                              AppEventsDisplayRoute.fullPath(
                                siteId: widget.siteId,
                              ),
                            );
                          },
                          child: Text(
                            AppLocalizations.of(context)!.app_appEventsOption,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                body: Center(
                  child: MultiBlocListener(
                    listeners: [
                      BlocListener<AppReplayBloc, AppReplayBlocState>(
                        listener: (context, appState) {
                          final game = appState.game;
                          if (game.status == GameStatus.playing &&
                              game.vsBot) {
                            _ensureBotRunning(context);
                          } else if (game.status == GameStatus.gameOver) {
                            _bot?.stop();
                            _bot = null;
                          }
                        },
                      ),
                      // A move of ours was rolled back: say why.
                      BlocListener<AppOptimisticBloc, AppOptimisticState>(
                        listenWhen: (prev, curr) =>
                            curr.meta.rollbackSeq != prev.meta.rollbackSeq &&
                            !curr.meta.silentError,
                        listener: (context, state) {
                          final message = _rollbackMessage(context, state.meta);
                          if (message == null) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(message)),
                          );
                        },
                      ),
                      BlocListener<AppSubmitBloc, BaseSubmitState<SubmitAppEvent>>(
                        listener: (context, submitState) {
                          if (submitState.submissionState.state == CommonSubmitBlocState_State.error) {
                            final errorCode = submitState.submissionState.errorCode;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(AppLocalizations.of(context)!.app_submissionErrorSnack(errorCode.toString()))),
                            );
                          }
                        },
                      ),
                    ],
                    child: TicTacToeBoard(siteId: widget.siteId),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

String? _rollbackMessage(BuildContext context, OptimisticSubmissionMeta meta) {
  final hyttaHub = HyttaHubLocalizations.of(context)!;
  switch (meta.status) {
    case SyncStatus.SYNC_STATUS_ERROR:
      final code = CommonSubmitBlocState_ErrorCode.valueOf(meta.errorCode) ??
          CommonSubmitBlocState_ErrorCode.networkError;
      return AppLocalizations.of(context)!
          .app_submissionErrorSnack(code.toString());
    case SyncStatus.SYNC_STATUS_TIMED_OUT:
      return hyttaHub.syncStatusTimedOut;
    case SyncStatus.SYNC_STATUS_CONFLICT:
      return hyttaHub.syncStatusConflict;
    default:
      return null;
  }
}

class TicTacToeBoard extends StatelessWidget {
  const TicTacToeBoard({super.key, required this.siteId});
  final String siteId;

  // StartGame and PlayAgain are one-shot setup events, not moves: they keep
  // going through AppSubmitBloc rather than the optimistic bloc.
  void _submitOneShot(BuildContext context, AppEvent appEvent) {
    final siteState = context.read<SiteReplayBloc>().state;
    final appState = context.read<AppReplayBloc>().state;
    final version = siteState.nextVersion > appState.nextVersion
        ? siteState.nextVersion
        : appState.nextVersion;
    final submitEvent = SubmitAppEvent()
      ..appEvent = appEvent
      ..siteEvent = (SubmitAppEvent_SiteEvent()..version = version)
      ..authorEmail = context.read<AuthBloc>().state.email;

    final submitBloc = context.read<AppSubmitBloc>();
    // Step 1: Update the payload and mark form as valid
    submitBloc.add(
      AppEventSubmission(
        updatedPayload: submitEvent,
        submission: CommonSubmitBlocEvent(isFormValid: true),
      ),
    );
    // Step 2: Trigger the submission
    submitBloc.add(
      AppEventSubmission(
        submission: CommonSubmitBlocEvent(submit: CommonSubmitBlocEvent_SubmitNow()),
      ),
    );
  }

  String _getPlayerName(BuildContext context, SiteReplayBlocState siteState, int playerId) {
    final l10n = AppLocalizations.of(context)!;
    if (playerId == 0) return l10n.app_botName;
    return siteState.members[playerId]?.name ??
        siteState.removedMembers[playerId]?.name ??
        l10n.app_unknownPlayer(playerId);
  }

  @override
  Widget build(BuildContext context) {
    // Lifecycle (hydrating, errors) comes from the replay bloc; the game
    // itself only from the optimistic bloc, which re-emits on every
    // authoritative update.
    return BlocBuilder<AppReplayBloc, AppReplayBlocState>(
      buildWhen: (prev, curr) => prev.state != curr.state,
      builder: (context, appState) {
        final errorWidget = handleAppReplayState(context, appState);
        if (errorWidget != null) return errorWidget;

        return BlocBuilder<AppOptimisticBloc, AppOptimisticState>(
          buildWhen: (prev, curr) =>
              !identical(prev.effective, curr.effective) ||
              prev.hasEffective() != curr.hasEffective(),
          builder: (context, optimisticState) {
            if (!optimisticState.hasEffective()) {
              return const CircularProgressIndicator();
            }
            return _buildGame(context, optimisticState.effective);
          },
        );
      },
    );
  }

  Widget _buildGame(BuildContext context, TicTacToeGame game) {
    final optimisticBloc = context.read<AppOptimisticBloc>();
    final siteState = context.read<SiteReplayBloc>().state;
    // Null for a non-member: then nothing is ours to play.
    final myMemberId = optimisticBloc.localMemberId() ?? -1;

    final l10n = AppLocalizations.of(context)!;
    final xName = _getPlayerName(context, siteState, game.xPlayerId);
    final oName = _getPlayerName(context, siteState, game.oPlayerId);

    final isPlayerX = myMemberId == game.xPlayerId;
    final isMyTurn = (game.turn == 1 && isPlayerX) ||
        (game.turn == 2 && myMemberId == game.oPlayerId);
    final opponentName = isPlayerX ? oName : xName;

    final String? result;
    if (game.status != GameStatus.gameOver) {
      result = null;
    } else if (game.winner == 3) {
      result = l10n.app_draw;
    } else {
      final winnerName = game.winner == 1 ? xName : oName;
      result = game.wonByTimeout
          ? l10n.app_playerWinsOnTime(winnerName)
          : l10n.app_playerWins(winnerName);
    }

    return CommonListViewLayout(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _PlayerChip(
                name: xName,
                symbol: "X",
                isTurn: game.status == GameStatus.playing && game.turn == 1,
                isMe: myMemberId == game.xPlayerId,
              ),
              const SizedBox(width: 24),
              _PlayerChip(
                name: oName,
                symbol: "O",
                isTurn: game.status == GameStatus.playing && game.turn == 2,
                isMe: myMemberId == game.oPlayerId,
              ),
            ],
          ),
        ),
        if (result != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: Center(
              child: Text(
                result,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        Center(
          child: SizedBox(
            width: 300,
            height: 300,
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
              ),
              itemCount: 9,
              itemBuilder: (context, index) {
                final cellValue = game.board[index];
                return GestureDetector(
                  key: Key('cell-$index'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    // The prediction flips the turn at once, so a second tap
                    // before the echo is not our turn any more.
                    if (game.status != GameStatus.playing ||
                        cellValue != 0 ||
                        !isMyTurn) {
                      return;
                    }
                    optimisticBloc.submit(
                      AppEvent(
                        move: AppEvent_Move(
                          x: index % 3,
                          y: index ~/ 3,
                          player: game.turn,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Theme.of(context).dividerColor,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        cellValue == 1 ? "X" : (cellValue == 2 ? "O" : ""),
                        style: TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        // Turn timer: countdown, then "Claim victory" for the waiting player.
        // Only active in two-player games on a shared backend.
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: InactivityTimerBanner(
            opponentName: opponentName,
            onClaim: (waitedMs) => optimisticBloc.submit(
              AppEvent(
                claimTimeoutWin: AppEvent_ClaimTimeoutWin(
                  waitedMs: Int64(waitedMs),
                ),
              ),
            ),
            child: const SizedBox.shrink(),
          ),
        ),
        if (game.status == GameStatus.notStarted)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: Column(
              children: [
                ElevatedButton(
                  onPressed: isPlayerX
                      ? () => _submitOneShot(
                            context,
                            AppEvent(startGame: AppEvent_StartGame(vsBot: false)),
                          )
                      : null,
                  child: Text(l10n.app_startMultiplayerGame),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: isPlayerX
                      ? () => _submitOneShot(
                            context,
                            AppEvent(startGame: AppEvent_StartGame(vsBot: true)),
                          )
                      : null,
                  child: Text(l10n.app_startBotGame),
                ),
              ],
            ),
          ),
        if (game.status == GameStatus.gameOver)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: Center(
              child: ElevatedButton(
                onPressed: isPlayerX
                    ? () => _submitOneShot(
                          context,
                          AppEvent(playAgain: AppEvent_PlayAgain()),
                        )
                    : null,
                child: Text(l10n.app_eventPlayAgain),
              ),
            ),
          ),
      ],
    );
  }
}

class _PlayerChip extends StatelessWidget {
  const _PlayerChip({
    required this.name,
    required this.symbol,
    required this.isTurn,
    required this.isMe,
  });

  final String name;
  final String symbol;
  final bool isTurn;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isTurn ? Theme.of(context).colorScheme.primaryContainer : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isTurn ? Theme.of(context).colorScheme.primary : Theme.of(context).dividerColor,
          width: 2,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            symbol,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isTurn ? Theme.of(context).colorScheme.onPrimaryContainer : null,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            isMe ? AppLocalizations.of(context)!.app_playerYou(name) : name,
            style: TextStyle(
              fontWeight: isTurn ? FontWeight.bold : FontWeight.normal,
              color: isTurn ? Theme.of(context).colorScheme.onPrimaryContainer : null,
            ),
          ),
        ],
      ),
    );
  }
}

class ScreenTitle extends StatelessWidget {
  const ScreenTitle({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SiteReplayBloc, SiteReplayBlocState>(
      builder: (context, siteState) {
        final siteName = siteState.name;

        return Text(siteName);
      },
    );
  }
}
