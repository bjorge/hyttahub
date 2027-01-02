// Copyright (c) 2025 bjorge

import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:hyttahub/account_widgets/account_screen.dart';
import 'package:hyttahub/auth_bloc/auth_bloc.dart';
import 'package:hyttahub/auth_bloc/base_hyttahub_auth.dart';
import 'package:hyttahub/auth_bloc/hyttahub_auth_user.dart';
import 'package:hyttahub/hyttahub_options.dart';
import 'package:hyttahub/l10n/intl_localizations.dart';
import 'package:hyttahub/preferences_cubits/login_cubit.dart';
import 'package:hyttahub/proto/account_events.pb.dart';
import 'package:hyttahub/proto/auth_bloc.pb.dart';
import 'package:hyttahub/proto/bloom_filter.pb.dart';
import 'package:hyttahub/proto/common_blocs.pb.dart';
import 'package:hyttahub/proto/hyttahub_implementation.pb.dart';
import 'package:hyttahub/service_blocs/service_replay_bloc.dart';
import 'package:hyttahub/service_widgets/email_signup_form.dart';
import 'package:hyttahub/service_widgets/login.dart';
import 'package:hyttahub/service_widgets/otp_login_form.dart';
import 'package:hyttahub/service_widgets/otp_verify_form.dart';
import 'package:hyttahub/storage/hyttahub_storage_factory.dart';
import 'package:hyttahub/storage/in_memory_hyttahub_storage.dart';
import 'package:hyttahub/utilities/bloom_filter.dart';
import 'package:material_ui/material_ui.dart';

class _MemStorage implements Storage {
  final _data = <String, dynamic>{};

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

class _FakeServiceReplayBloc extends ServiceReplayBloc {
  _FakeServiceReplayBloc(ServiceReplayBlocState initialState)
    : super(storage: InMemoryHyttaHubStorage(), useIsolates: false) {
    emit(initialState);
  }
}

class _FakeAuth implements BaseHyttaHubAuth {
  String nextOtpId = 'otp-123';
  Object? verifyError;
  final List<String> requestedEmails = [];
  final List<(String, String)> verifiedCodes = [];

  @override
  Future<HyttaHubAuthUser?> getCurrentUser() async => null;

  @override
  Future<String> requestOtp(String email) async {
    requestedEmails.add(email);
    return nextOtpId;
  }

  @override
  Future<HyttaHubAuthUser?> signInWithOtp(String otpId, String code) async {
    verifiedCodes.add((otpId, code));
    if (verifyError != null) throw verifyError!;
    return HyttaHubAuthUser(
      email: requestedEmails.last,
      emailVerified: true,
      uid: 'uid-1',
    );
  }

  @override
  Future<HyttaHubAuthUser?> signInWithEmailAndPassword(String email, String password) =>
      throw UnimplementedError();

  @override
  Future<HyttaHubAuthUser?> createUserWithEmailAndPassword(String email, String password) =>
      throw UnimplementedError();

  @override
  Future<void> signOut() async {}

  @override
  Future<void> sendPasswordResetEmail(String email) async {}

  @override
  Future<void> deleteAccount() async {}

  @override
  Future<void> sendEmailVerification() async {}
}

Widget _wrapLoginScreen({
  required AuthBloc authBloc,
  required ServiceReplayBloc serviceReplayBloc,
  required CreateAccountCubit createAccountCubit,
  bool serviceLogin = false,
}) {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => LoginScreen(serviceLogin: serviceLogin),
      ),
    ],
  );
  return MultiBlocProvider(
    providers: [
      BlocProvider<AuthBloc>.value(value: authBloc),
      BlocProvider<ServiceReplayBloc>.value(value: serviceReplayBloc),
      BlocProvider<CreateAccountCubit>.value(value: createAccountCubit),
    ],
    child: MaterialApp.router(
      scaffoldMessengerKey: HyttaHubOptions.scaffoldMessengerKey,
      localizationsDelegates: HyttaHubLocalizations.localizationsDelegates,
      supportedLocales: HyttaHubLocalizations.supportedLocales,
      routerConfig: router,
    ),
  );
}

void main() {
  setUp(() {
    HydratedBloc.storage = _MemStorage();
    HyttaHubStorageFactory.clear();
  });

  tearDown(() {
    HyttaHubOptions.scaffoldMessengerKey.currentState?.clearSnackBars();
  });

  group('LoginScreen OTP UI', () {
    Future<void> pumpUntilSettled(WidgetTester tester) => tester.pumpAndSettle(
      const Duration(milliseconds: 100),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 2),
    );

    testWidgets('shows single email-only OtpLoginForm in OTP mode even when CreateAccountCubit is true', (tester) async {
      HyttaHubOptions.implementation = HyttaHubImplementation(
        storage: StorageEnum.cloud,
        authMode: AuthModeEnum.otp,
        cloudRootCollection: 'test',
      );

      final fakeAuth = _FakeAuth();
      final authBloc = AuthBloc(auth: fakeAuth)
        ..add(AuthBlocEvent(startup: AuthBlocEvent_AppStartup()));
      final serviceBloc = _FakeServiceReplayBloc(
        ServiceReplayBlocState(state: CommonReplayStateEnum.listening),
      );
      final createAccountCubit = CreateAccountCubit('test:otp')
        ..setCreateAccount(true);
      addTearDown(() async {
        await authBloc.close();
        await serviceBloc.close();
        await createAccountCubit.close();
      });

      await tester.pumpWidget(
        _wrapLoginScreen(
          authBloc: authBloc,
          serviceReplayBloc: serviceBloc,
          createAccountCubit: createAccountCubit,
        ),
      );
      await pumpUntilSettled(tester);

      expect(find.byType(OtpLoginForm), findsOneWidget);
      expect(find.byType(EmailSignupForm), findsNothing);
      expect(find.text('Password'), findsNothing);
      expect(find.text('Need to create an account?'), findsNothing);
      expect(find.text('Already have an account?'), findsNothing);

      // Submit email to request OTP
      await tester.enterText(find.byType(TextFormField), 'alice@example.com');
      await tester.pump();
      await tester.tap(find.byIcon(Icons.check));
      await pumpUntilSettled(tester);

      expect(fakeAuth.requestedEmails, ['alice@example.com']);
      expect(find.byType(OtpVerifyForm), findsOneWidget);
      expect(find.textContaining('alice@example.com'), findsWidgets);

      // Dismiss the floating OTP-sent snackbar before interacting with the form
      await tester.tap(find.text('Dismiss'));
      await pumpUntilSettled(tester);

      // Enter wrong code -> stays on OtpVerifyForm
      fakeAuth.verifyError = Exception('wrong otp');
      await tester.enterText(find.byType(TextFormField), '00000000');
      await tester.pump();
      await tester.tap(find.byIcon(Icons.check));
      await pumpUntilSettled(tester);

      expect(fakeAuth.verifiedCodes, [('otp-123', '00000000')]);
      expect(find.byType(OtpVerifyForm), findsOneWidget);

      // Dismiss the floating error snackbar before tapping Resend Code
      await tester.tap(find.text('Dismiss'));
      await pumpUntilSettled(tester);

      // Resend code
      fakeAuth.nextOtpId = 'otp-456';
      await tester.tap(find.text('Resend Code'));
      await pumpUntilSettled(tester);
      expect(fakeAuth.requestedEmails, ['alice@example.com', 'alice@example.com']);
      expect(find.byType(OtpVerifyForm), findsOneWidget);

      await tester.tap(find.text('Dismiss'));
      await pumpUntilSettled(tester);

      // Use Different Email -> returns to OtpLoginForm
      await tester.tap(find.text('Use Different Email'));
      await pumpUntilSettled(tester);
      expect(find.byType(OtpLoginForm), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('preserves password EmailSignupForm when authMode is password', (tester) async {
      HyttaHubOptions.implementation = HyttaHubImplementation(
        storage: StorageEnum.cloud,
        authMode: AuthModeEnum.password,
        cloudRootCollection: 'test',
      );

      final fakeAuth = _FakeAuth();
      final authBloc = AuthBloc(auth: fakeAuth)
        ..add(AuthBlocEvent(startup: AuthBlocEvent_AppStartup()));
      final serviceBloc = _FakeServiceReplayBloc(
        ServiceReplayBlocState(state: CommonReplayStateEnum.listening),
      );
      final createAccountCubit = CreateAccountCubit('test:pw')
        ..setCreateAccount(true);
      addTearDown(() async {
        await authBloc.close();
        await serviceBloc.close();
        await createAccountCubit.close();
      });

      await tester.pumpWidget(
        _wrapLoginScreen(
          authBloc: authBloc,
          serviceReplayBloc: serviceBloc,
          createAccountCubit: createAccountCubit,
        ),
      );
      await pumpUntilSettled(tester);

      expect(find.byType(EmailSignupForm), findsOneWidget);
      expect(find.byType(OtpLoginForm), findsNothing);

      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('enforces service admin bloom filter on OtpLoginForm when serviceLogin=true', (tester) async {
      HyttaHubOptions.implementation = HyttaHubImplementation(
        storage: StorageEnum.cloud,
        authMode: AuthModeEnum.otp,
        cloudRootCollection: 'test',
      );

      final bloom = BloomFilterProcessor(
        size: defaultBloomFilterSize,
        hashCount: defaultBloomFilterHashCount,
      )..add('admin@example.com');

      final fakeAuth = _FakeAuth();
      final authBloc = AuthBloc(auth: fakeAuth, serviceLogin: true)
        ..add(AuthBlocEvent(startup: AuthBlocEvent_AppStartup()));
      final serviceBloc = _FakeServiceReplayBloc(
        ServiceReplayBlocState(
          state: CommonReplayStateEnum.listening,
          filter: BloomFilter(
            size: bloom.size,
            hashCount: bloom.hashCount,
            bitArray: bloom.bitArray,
          ),
        ),
      );
      final createAccountCubit = CreateAccountCubit('test:svc');
      addTearDown(() async {
        await authBloc.close();
        await serviceBloc.close();
        await createAccountCubit.close();
      });

      await tester.pumpWidget(
        _wrapLoginScreen(
          authBloc: authBloc,
          serviceReplayBloc: serviceBloc,
          createAccountCubit: createAccountCubit,
          serviceLogin: true,
        ),
      );
      await pumpUntilSettled(tester);

      expect(find.byType(OtpLoginForm), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), 'notadmin@example.com');
      await tester.pump();
      expect(find.text('Not a service admin'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), 'admin@example.com');
      await tester.pump();
      expect(find.text('Not a service admin'), findsNothing);

      await tester.pumpWidget(const SizedBox());
    });
  });

  group('AccountInitializingWidget OTP terms behavior', () {
    testWidgets('initializes termsVersion=0 and policyVersion=0 in OTP mode', (tester) async {
      final memStorage = InMemoryHyttaHubStorage();
      HyttaHubStorageFactory.setStorage(StorageEnum.memory, memStorage);
      HyttaHubOptions.implementation = HyttaHubImplementation(
        storage: StorageEnum.memory,
        authMode: AuthModeEnum.otp,
        cloudRootCollection: 'test',
      );

      final serviceBloc = _FakeServiceReplayBloc(
        ServiceReplayBlocState(
          state: CommonReplayStateEnum.listening,
          termsVersion: 3,
          privacyVersion: 2,
        ),
      );
      addTearDown(() => serviceBloc.close());

      await tester.pumpWidget(
        BlocProvider<ServiceReplayBloc>.value(
          value: serviceBloc,
          child: MaterialApp(
            localizationsDelegates: HyttaHubLocalizations.localizationsDelegates,
            supportedLocales: HyttaHubLocalizations.supportedLocales,
            home: const AccountInitializingWidget(email: 'otpuser@example.com'),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      final docs = await memStorage.getCollection(
        'hyttahub/test/accounts/otpuser@example.com/account_events',
      );
      expect(docs, hasLength(1));
      final event = AccountEvent.fromBuffer(base64Decode(docs.first['p'] as String));
      expect(event.initialEvent.terms.termsVersion, 0);
      expect(event.initialEvent.terms.policyVersion, 0);

      await tester.pumpWidget(const SizedBox());
    });
  });
}
