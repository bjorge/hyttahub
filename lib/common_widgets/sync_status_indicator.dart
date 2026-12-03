// Copyright (c) 2026 bjorge

import 'package:material_ui/material_ui.dart';
import 'package:hyttahub/common_blocs/base_optimistic_bloc.dart';
import 'package:hyttahub/l10n/intl_localizations.dart';

/// Returns a tooltip for [meta], or null to use the default one. Lets an app
/// describe its own tags ("Ending turn…", "Drawing card…").
typedef SyncStatusTooltipBuilder =
    String? Function(BuildContext context, OptimisticSubmissionMeta meta);

/// WhatsApp-style sync status for a [BaseOptimisticBloc]:
///
/// * single check — submitted, waiting for the server echo;
/// * double check — in sync with the server;
/// * sync problem — rolled back after a write error, timeout or conflict.
///
/// Rebuilds only when the status or the pending count changes. Set [hidden]
/// where sync is meaningless (e.g. offline games against a bot).
class SyncStatusIndicator extends StatelessWidget {
  const SyncStatusIndicator({
    super.key,
    required this.bloc,
    this.hidden = false,
    this.syncedColor = Colors.lightBlueAccent,
    this.pendingColor = Colors.amberAccent,
    this.problemColor = Colors.orangeAccent,
    this.iconSize = 20,
    this.boxSize = 36,
    this.padding = const EdgeInsets.symmetric(horizontal: 4),
    this.tooltipBuilder,
  });

  final BaseOptimisticBloc bloc;
  final bool hidden;
  final Color syncedColor;
  final Color pendingColor;
  final Color problemColor;
  final double iconSize;
  final double boxSize;
  final EdgeInsetsGeometry padding;
  final SyncStatusTooltipBuilder? tooltipBuilder;

  static bool _same(OptimisticSubmissionMeta a, OptimisticSubmissionMeta b) =>
      a.status == b.status &&
      a.pending.length == b.pending.length &&
      a.pending.map((p) => p.tag).join('\u0000') ==
          b.pending.map((p) => p.tag).join('\u0000');

  @override
  Widget build(BuildContext context) {
    if (hidden) return const SizedBox.shrink();
    return StreamBuilder<OptimisticSubmissionMeta>(
      stream: bloc.metaStream.distinct(_same),
      initialData: bloc.meta,
      builder: (context, snapshot) => SyncStatusIcon(
        meta: snapshot.data ?? bloc.meta,
        syncedColor: syncedColor,
        pendingColor: pendingColor,
        problemColor: problemColor,
        iconSize: iconSize,
        boxSize: boxSize,
        padding: padding,
        tooltipBuilder: tooltipBuilder,
      ),
    );
  }
}

/// The icon [SyncStatusIndicator] draws for one [meta], without a bloc.
class SyncStatusIcon extends StatelessWidget {
  const SyncStatusIcon({
    super.key,
    required this.meta,
    this.syncedColor = Colors.lightBlueAccent,
    this.pendingColor = Colors.amberAccent,
    this.problemColor = Colors.orangeAccent,
    this.iconSize = 20,
    this.boxSize = 36,
    this.padding = const EdgeInsets.symmetric(horizontal: 4),
    this.tooltipBuilder,
  });

  final OptimisticSubmissionMeta meta;
  final Color syncedColor;
  final Color pendingColor;
  final Color problemColor;
  final double iconSize;
  final double boxSize;
  final EdgeInsetsGeometry padding;
  final SyncStatusTooltipBuilder? tooltipBuilder;

  @override
  Widget build(BuildContext context) {
    final l10n = HyttaHubLocalizations.of(context)!;
    final IconData icon;
    final Color color;
    final String defaultTooltip;

    switch (meta.status) {
      case SyncStatus.SYNC_STATUS_ERROR:
        icon = Icons.sync_problem;
        color = problemColor;
        defaultTooltip = l10n.syncStatusError;
      case SyncStatus.SYNC_STATUS_TIMED_OUT:
        icon = Icons.sync_problem;
        color = problemColor;
        defaultTooltip = l10n.syncStatusTimedOut;
      case SyncStatus.SYNC_STATUS_CONFLICT:
        icon = Icons.sync_problem;
        color = problemColor;
        defaultTooltip = l10n.syncStatusConflict;
      case SyncStatus.SYNC_STATUS_PENDING:
        icon = Icons.check;
        color = pendingColor;
        defaultTooltip = l10n.syncStatusPending(meta.pending.length);
      default:
        icon = Icons.done_all;
        color = syncedColor;
        defaultTooltip = l10n.syncStatusSynced;
    }

    return Tooltip(
      message: tooltipBuilder?.call(context, meta) ?? defaultTooltip,
      child: Padding(
        padding: padding,
        child: SizedBox(
          width: boxSize,
          height: boxSize,
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: Icon(
                icon,
                key: ValueKey('${icon.codePoint}_${color.toARGB32()}'),
                color: color,
                size: iconSize,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
