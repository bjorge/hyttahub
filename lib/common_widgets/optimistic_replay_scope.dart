// Copyright (c) 2026 bjorge

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hyttahub/collection_paths.dart';
import 'package:hyttahub/common_blocs/allowed_emails_bloc.dart';
import 'package:hyttahub/common_blocs/base_optimistic_bloc.dart';
import 'package:hyttahub/common_blocs/base_replay_bloc.dart';
import 'package:hyttahub/common_blocs/inactivity_timer_bloc.dart';
import 'package:hyttahub/proto/allowed_emails_bloc.pb.dart';
import 'package:hyttahub/proto/common_blocs.pb.dart';
import 'package:hyttahub/site_blocs/site_replay_bloc.dart';

/// Creates the app's optimistic bloc. [context] can read [SiteReplayBloc],
/// the app replay bloc, [SiteAllowedEmailsBloc] and anything provided above
/// the scope (e.g. `AuthBloc`).
typedef OptimisticBlocFactory<O extends BaseOptimisticBloc> =
    O Function(BuildContext context);

/// Creates the app's inactivity timer binder. [context] can also read the
/// optimistic bloc.
typedef InactivityTimerBinderBuilder =
    InactivityTimerBinder Function(
      BuildContext context,
      InactivityTimerBloc timer,
    );

/// Provides everything one site's screens need for optimistic play:
///
/// * [SiteReplayBloc] and the app's replay bloc [A], both listening;
/// * [SiteAllowedEmailsBloc], fetching;
/// * the app's optimistic bloc [O];
/// * if [createBinder] is given, an [InactivityTimerBloc] and the binder that
///   feeds it. Apps without a turn timer pass none and get no timer bloc.
///
/// Everything lives and dies with the scope (i.e. the site's route), and
/// none of it beyond the replay blocs is hydrated.
///
/// The scope only provides. Gating on the allowed-emails fetch or the site
/// replay state stays in [child], as it is app specific.
class OptimisticReplayScope<
  A extends BaseReplayBloc,
  O extends BaseOptimisticBloc
>
    extends StatelessWidget {
  const OptimisticReplayScope({
    super.key,
    required this.siteId,
    required this.createAppReplayBloc,
    required this.createOptimisticBloc,
    this.createBinder,
    this.keyPrefix = 'site',
    required this.child,
  });

  final String siteId;
  final A Function(String siteId) createAppReplayBloc;
  final OptimisticBlocFactory<O> createOptimisticBloc;
  final InactivityTimerBinderBuilder? createBinder;

  /// Prefix for the providers' keys, which also include [siteId].
  final String keyPrefix;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    Widget inner = child;
    final binderBuilder = createBinder;
    if (binderBuilder != null) {
      inner = BlocProvider<InactivityTimerBloc>(
        key: Key('InactivityTimerBloc-$keyPrefix-$siteId'),
        create: (_) => InactivityTimerBloc(),
        child: _BinderHost(builder: binderBuilder, child: inner),
      );
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider<SiteReplayBloc>(
          key: Key('SiteReplayBloc-$keyPrefix-$siteId'),
          create: (_) =>
              SiteReplayBloc(siteId)..add(CommonReplayBlocEvent(listen: true)),
        ),
        BlocProvider<A>(
          key: Key('AppReplayBloc-$keyPrefix-$siteId'),
          create: (_) =>
              createAppReplayBloc(siteId)
                ..add(CommonReplayBlocEvent(listen: true)),
        ),
        BlocProvider<SiteAllowedEmailsBloc>(
          key: Key('SiteAllowedEmailsBloc-$keyPrefix-$siteId'),
          create: (_) =>
              SiteAllowedEmailsBloc(collectionSiteUsersPath(siteId))..add(
                AllowedEmailsBlocEvent(
                  fetchNow: AllowedEmailsBlocEvent_FetchedAllowedEmails(),
                ),
              ),
        ),
      ],
      child: BlocProvider<O>(
        key: Key('OptimisticBloc-$keyPrefix-$siteId'),
        // Not lazy: it should be tracking authoritative state before the
        // first submit, not start doing so on it.
        lazy: false,
        create: createOptimisticBloc,
        child: inner,
      ),
    );
  }
}

/// Owns the binder: created once below the providers, closed with the scope.
class _BinderHost extends StatefulWidget {
  const _BinderHost({required this.builder, required this.child});

  final InactivityTimerBinderBuilder builder;
  final Widget child;

  @override
  State<_BinderHost> createState() => _BinderHostState();
}

class _BinderHostState extends State<_BinderHost> {
  InactivityTimerBinder? _binder;

  @override
  void initState() {
    super.initState();
    _binder = widget.builder(context, context.read<InactivityTimerBloc>());
  }

  @override
  void dispose() {
    _binder?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
