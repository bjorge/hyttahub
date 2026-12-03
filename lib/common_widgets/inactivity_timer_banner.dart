// Copyright (c) 2026 bjorge

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hyttahub/common_blocs/inactivity_timer_bloc.dart';
import 'package:hyttahub/l10n/intl_localizations.dart';

/// Wraps a board's action bar with the turn inactivity countdown.
///
/// * hidden — shows [child] unchanged;
/// * counting — a timer badge next to [child];
/// * expired, for the player whose turn it is — a red `0:00` badge next to
///   [expiredMoverChild], or [child] if none is given. Keep the controls
///   there if the turn needs them: replacing them would leave no way to end
///   the turn, and so no event to restart the clock. A board whose moves are
///   made elsewhere (e.g. by tapping a card) can show a warning instead;
/// * expired, for the waiting player — a "Claim victory" button that opens a
///   confirmation dialog (keep waiting / claim / cancel).
///
/// [onClaim] receives the milliseconds waited, for the app's claim event.
/// Reads the [InactivityTimerBloc] from [bloc] or from context.
class InactivityTimerBanner extends StatelessWidget {
  const InactivityTimerBanner({
    super.key,
    required this.child,
    required this.onClaim,
    this.expiredMoverChild,
    this.bloc,
    this.opponentName = '',
    this.countingColor = Colors.amber,
    this.expiredColor = Colors.red,
    this.expiredTextColor = Colors.redAccent,
    this.claimButtonColor,
    this.claimIconColor = Colors.amberAccent,
    this.badgeFontSize = 12,
    this.spacing = 8,
  });

  final Widget child;
  final void Function(int waitedMs) onClaim;

  /// Shown instead of [child] next to the expired badge, for the player
  /// whose turn it is.
  final Widget? expiredMoverChild;
  final InactivityTimerBloc? bloc;
  final String opponentName;
  final Color countingColor;
  final Color expiredColor;
  final Color expiredTextColor;

  /// Defaults to `Colors.red.shade700`.
  final Color? claimButtonColor;
  final Color claimIconColor;
  final double badgeFontSize;
  final double spacing;

  static String formatSeconds(int seconds) =>
      '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InactivityTimerBloc, InactivityTimerState>(
      bloc: bloc,
      builder: (context, timer) {
        switch (timer.phase) {
          case InactivityTimerState_Phase.PHASE_COUNTING:
            return _withBadge(
              context,
              Icons.timer,
              formatSeconds(timer.secondsRemaining),
              countingColor,
              countingColor,
            );
          case InactivityTimerState_Phase.PHASE_EXPIRED:
            if (timer.canClaim) return _claimButton(context, timer);
            return _withBadge(
              context,
              Icons.timer_off,
              formatSeconds(0),
              expiredColor,
              expiredTextColor,
              content: expiredMoverChild,
            );
          default:
            return child;
        }
      },
    );
  }

  Widget _withBadge(
    BuildContext context,
    IconData icon,
    String text,
    Color border,
    Color foreground, {
    Widget? content,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Tooltip(
          message: HyttaHubLocalizations.of(context)!.inactivityTimerTooltip,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: border.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: border, width: 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: badgeFontSize + 2, color: foreground),
                const SizedBox(width: 4),
                Text(
                  text,
                  style: TextStyle(
                    color: foreground,
                    fontSize: badgeFontSize,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(width: spacing),
        Flexible(child: content ?? child),
      ],
    );
  }

  Widget _claimButton(BuildContext context, InactivityTimerState timer) {
    final l10n = HyttaHubLocalizations.of(context)!;
    final timerBloc = bloc ?? context.read<InactivityTimerBloc>();
    return Center(
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: claimButtonColor ?? Colors.red.shade700,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 3,
        ),
        onPressed: () => _showConfirmDialog(context, timerBloc, timer),
        icon: Icon(Icons.timer_off, size: 16, color: claimIconColor),
        label: Text(
          l10n.inactivityClaimVictory,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
      ),
    );
  }

  void _showConfirmDialog(
    BuildContext context,
    InactivityTimerBloc timerBloc,
    InactivityTimerState timer,
  ) {
    final l10n = HyttaHubLocalizations.of(context)!;
    final extensionSeconds = timer.extensionMs > 0
        ? timer.extensionMs ~/ 1000
        : InactivityTimerBloc.defaultExtension.inSeconds;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.inactivityDialogTitle),
        content: Text(
          opponentName.isEmpty
              ? l10n.inactivityDialogBodyUnnamed
              : l10n.inactivityDialogBody(opponentName),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              timerBloc.extend();
            },
            child: Text(l10n.inactivityKeepWaiting(extensionSeconds)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.of(dialogContext).pop();
              // Still claimable? The opponent may have moved meanwhile.
              if (timerBloc.state.canClaim) {
                onClaim(timerBloc.currentWaitedMs);
              }
            },
            child: Text(l10n.inactivityClaimVictory),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
        ],
      ),
    );
  }
}
