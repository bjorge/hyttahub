// Copyright (c) 2026 bjorge

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:hyttahub/common_blocs/allowed_emails_bloc.dart';
import 'package:hyttahub/common_blocs/base_optimistic_bloc.dart';
import 'package:hyttahub/common_blocs/inactivity_timer_bloc.dart';
import 'package:hyttahub/common_widgets/inactivity_timer_banner.dart';
import 'package:hyttahub/common_widgets/optimistic_replay_scope.dart';
import 'package:hyttahub/common_widgets/sync_status_indicator.dart';
import 'package:hyttahub/hyttahub_options.dart';
import 'package:hyttahub/l10n/intl_localizations.dart';
import 'package:hyttahub/proto/hyttahub_implementation.pb.dart';
import 'package:hyttahub/site_blocs/site_replay_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:protobuf/protobuf.dart';

import '../proto/optimistic_test.pb.dart';

Widget app(Widget child) => MaterialApp(
  localizationsDelegates: HyttaHubLocalizations.localizationsDelegates,
  supportedLocales: HyttaHubLocalizations.supportedLocales,
  home: Scaffold(body: Center(child: child)),
);

/// Timer bloc whose state a test can set directly.
class StubTimerBloc extends InactivityTimerBloc {
  int extends_ = 0;

  void force(InactivityTimerState state) => emit(state..freeze());

  @override
  void extend() => extends_++;

  @override
  int get currentWaitedMs => 61000;
}

class MemoryStorage implements Storage {
  final Map<String, dynamic> _data = {};
  @override
  dynamic read(String key) => _data[key];
  @override
  Future<void> write(String key, dynamic value) async => _data[key] = value;
  @override
  Future<void> delete(String key) async => _data.remove(key);
  @override
  Future<void> clear() async => _data.clear();
  @override
  Future<void> close() async {}
}

/// A distinct replay bloc type to stand in for an app's AppReplayBloc.
class FakeAppReplayBloc extends SiteReplayBloc {
  FakeAppReplayBloc(super.collectionName) : super(useIsolates: false);
}

class ScopeOptimisticBloc
    extends BaseOptimisticBloc<TestOptimisticState, SiteReplayBlocState> {
  ScopeOptimisticBloc(BuildContext context)
    : super(
        TestOptimisticState()..freeze(),
        siteId: 's',
        appReplay: context.read<FakeAppReplayBloc>(),
        siteReplay: context.read<SiteReplayBloc>(),
        allowedEmails: context.read<SiteAllowedEmailsBloc>(),
      );

  @override
  TestOptimisticState buildState(
    OptimisticSubmissionMeta meta,
    GeneratedMessage? effective,
  ) => TestOptimisticState(meta: meta);

  @override
  OptimisticSubmissionMeta stateMeta(TestOptimisticState state) => state.meta;

  @override
  GeneratedMessage? stateEffective(TestOptimisticState state) => null;

  @override
  ErasedOptimisticAdapter? adapterFor(SiteReplayBlocState replayState) => null;

  @override
  Map<int, String> replayEventsMap(SiteReplayBlocState replayState) =>
      replayState.events;
}

class FakeBinder implements InactivityTimerBinder {
  FakeBinder(this.timer);
  final InactivityTimerBloc timer;
  bool closed = false;
  @override
  Future<void> close() async => closed = true;
}

void main() {
  group('SyncStatusIcon', () {
    Future<void> pumpMeta(
      WidgetTester tester,
      OptimisticSubmissionMeta meta, {
      SyncStatusTooltipBuilder? tooltipBuilder,
    }) => tester.pumpWidget(
      app(SyncStatusIcon(meta: meta, tooltipBuilder: tooltipBuilder)),
    );

    testWidgets('synced: double check', (tester) async {
      await pumpMeta(tester, OptimisticSubmissionMeta());
      expect(find.byIcon(Icons.done_all), findsOneWidget);
      expect(find.byTooltip('In sync with server'), findsOneWidget);
    });

    testWidgets('pending: single check with the count', (tester) async {
      await pumpMeta(
        tester,
        OptimisticSubmissionMeta(
          status: SyncStatus.SYNC_STATUS_PENDING,
          pending: [
            PendingSubmission(version: 3),
            PendingSubmission(version: 4),
          ],
        ),
      );
      expect(find.byIcon(Icons.check), findsOneWidget);
      expect(
        find.byTooltip('Move sent (2 in flight): waiting for server'),
        findsOneWidget,
      );
    });

    for (final status in [
      SyncStatus.SYNC_STATUS_ERROR,
      SyncStatus.SYNC_STATUS_TIMED_OUT,
      SyncStatus.SYNC_STATUS_CONFLICT,
    ]) {
      testWidgets('$status: sync problem', (tester) async {
        await pumpMeta(tester, OptimisticSubmissionMeta(status: status));
        expect(find.byIcon(Icons.sync_problem), findsOneWidget);
      });
    }

    testWidgets('an app can describe its own tags', (tester) async {
      await pumpMeta(
        tester,
        OptimisticSubmissionMeta(
          status: SyncStatus.SYNC_STATUS_PENDING,
          pending: [PendingSubmission(tag: 'ending_turn')],
        ),
        tooltipBuilder: (context, meta) =>
            meta.hasPendingTag('ending_turn') ? 'Ending turn' : null,
      );
      expect(find.byTooltip('Ending turn'), findsOneWidget);
    });
  });

  group('InactivityTimerBanner', () {
    late StubTimerBloc bloc;
    late List<int> claims;

    setUp(() {
      bloc = StubTimerBloc();
      claims = [];
    });
    tearDown(() => bloc.close());

    Future<void> pumpBanner(WidgetTester tester) => tester.pumpWidget(
      app(
        InactivityTimerBanner(
          bloc: bloc,
          opponentName: 'Ada',
          onClaim: claims.add,
          child: const Text('actions'),
        ),
      ),
    );

    testWidgets('hidden: only the child', (tester) async {
      await pumpBanner(tester);
      expect(find.text('actions'), findsOneWidget);
      expect(find.byIcon(Icons.timer), findsNothing);
    });

    testWidgets('counting: badge beside the child', (tester) async {
      await pumpBanner(tester);
      bloc.force(
        InactivityTimerState(
          phase: InactivityTimerState_Phase.PHASE_COUNTING,
          secondsRemaining: 75,
        ),
      );
      await tester.pump();
      expect(find.text('1:15'), findsOneWidget);
      expect(find.text('actions'), findsOneWidget);
    });

    testWidgets('expired for the mover: red badge, controls kept', (
      tester,
    ) async {
      await pumpBanner(tester);
      bloc.force(
        InactivityTimerState(phase: InactivityTimerState_Phase.PHASE_EXPIRED),
      );
      await tester.pump();
      expect(find.text('0:00'), findsOneWidget);
      expect(find.text('actions'), findsOneWidget);
      expect(find.text('Claim victory'), findsNothing);
    });

    testWidgets('expired for the mover: expiredMoverChild replaces the child', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          InactivityTimerBanner(
            bloc: bloc,
            onClaim: claims.add,
            expiredMoverChild: const Text('opponent may claim'),
            child: const Text('actions'),
          ),
        ),
      );
      expect(find.text('opponent may claim'), findsNothing);

      bloc.force(
        InactivityTimerState(phase: InactivityTimerState_Phase.PHASE_EXPIRED),
      );
      await tester.pump();
      expect(find.text('0:00'), findsOneWidget);
      expect(find.text('opponent may claim'), findsOneWidget);
      expect(find.text('actions'), findsNothing);
    });

    InactivityTimerState claimable() =>InactivityTimerState(
      phase: InactivityTimerState_Phase.PHASE_EXPIRED,
      isWaitingOnOther: true,
      canClaim: true,
      extensionMs: 10000,
    );

    testWidgets('expired for the waiter: claim through the dialog', (
      tester,
    ) async {
      await pumpBanner(tester);
      bloc.force(claimable());
      await tester.pump();
      expect(find.text('actions'), findsNothing);

      await tester.tap(find.text('Claim victory'));
      await tester.pumpAndSettle();
      expect(
        find.text('Keep waiting for Ada, or claim the victory now?'),
        findsOneWidget,
      );
      expect(find.text('Keep waiting (+10s)'), findsOneWidget);

      await tester.tap(
        find.widgetWithText(ElevatedButton, 'Claim victory').last,
      );
      await tester.pumpAndSettle();
      expect(claims, [61000]);
    });

    testWidgets('"Keep waiting" extends instead of claiming', (tester) async {
      await pumpBanner(tester);
      bloc.force(claimable());
      await tester.pump();
      await tester.tap(find.text('Claim victory'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Keep waiting (+10s)'));
      await tester.pumpAndSettle();
      expect(bloc.extends_, 1);
      expect(claims, isEmpty);
    });

    testWidgets('no claim if the opponent moved while the dialog was open', (
      tester,
    ) async {
      await pumpBanner(tester);
      bloc.force(claimable());
      await tester.pump();
      await tester.tap(find.text('Claim victory'));
      await tester.pumpAndSettle();
      bloc.force(InactivityTimerState());
      await tester.tap(
        find.widgetWithText(ElevatedButton, 'Claim victory').last,
      );
      await tester.pumpAndSettle();
      expect(claims, isEmpty);
    });
  });

  group('OptimisticReplayScope', () {
    setUp(() {
      HydratedBloc.storage = MemoryStorage();
      HyttaHubOptions.implementation = HyttaHubImplementation(
        storage: StorageEnum.memory,
        useIsolates: false,
      );
    });
    tearDown(() => HyttaHubOptions.implementation = null);

    Future<BuildContext> pumpScope(
      WidgetTester tester, {
      InactivityTimerBinderBuilder? createBinder,
    }) async {
      late BuildContext inner;
      await tester.pumpWidget(
        app(
          OptimisticReplayScope<FakeAppReplayBloc, ScopeOptimisticBloc>(
            siteId: 'site1',
            createAppReplayBloc: FakeAppReplayBloc.new,
            createOptimisticBloc: ScopeOptimisticBloc.new,
            createBinder: createBinder,
            child: Builder(
              builder: (context) {
                inner = context;
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      await tester.pump();
      return inner;
    }

    testWidgets('provides the replay and optimistic blocs', (tester) async {
      final context = await pumpScope(tester);
      expect(context.read<SiteReplayBloc>(), isNotNull);
      expect(context.read<FakeAppReplayBloc>(), isNotNull);
      expect(context.read<SiteAllowedEmailsBloc>(), isNotNull);
      final optimistic = context.read<ScopeOptimisticBloc>();
      expect(optimistic.meta.status, SyncStatus.SYNC_STATUS_SYNCED);
      // No binder: no timer bloc.
      expect(
        () => context.read<InactivityTimerBloc>(),
        throwsA(isA<ProviderNotFoundException>()),
      );
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('with a binder: provides the timer, closes the binder', (
      tester,
    ) async {
      FakeBinder? binder;
      final context = await pumpScope(
        tester,
        createBinder: (context, timer) {
          // The binder can read the optimistic bloc.
          context.read<ScopeOptimisticBloc>();
          return binder = FakeBinder(timer);
        },
      );
      expect(binder, isNotNull);
      expect(
        identical(binder!.timer, context.read<InactivityTimerBloc>()),
        isTrue,
      );
      expect(binder!.closed, isFalse);

      await tester.pumpWidget(const SizedBox());
      expect(binder!.closed, isTrue);
    });
  });
}
