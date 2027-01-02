// Copyright (c) 2025 bjorge

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:hyttahub/auth_bloc/auth_bloc.dart';
import 'package:hyttahub/auth_bloc/base_hyttahub_auth.dart';
import 'package:hyttahub/auth_bloc/hyttahub_auth_user.dart';
import 'package:hyttahub/hyttahub_options.dart';
import 'package:hyttahub/preferences_cubits/platform_cubit.dart';
import 'package:hyttahub/proto/auth_bloc.pb.dart';
import 'package:hyttahub/proto/hyttahub_implementation.pb.dart';
import 'package:hyttahub/utilities/persistence_registries.dart';

class _FakeOtpAuth implements BaseHyttaHubAuth {
  HyttaHubAuthUser? currentUser;
  String nextOtpId = 'otp-id-1';
  Object? requestOtpError;
  Object? signInWithOtpError;
  final List<String> requestedEmails = [];
  final List<(String, String)> verifiedAttempts = [];

  @override
  Future<HyttaHubAuthUser?> getCurrentUser() async => currentUser;

  @override
  Future<String> requestOtp(String email) async {
    requestedEmails.add(email);
    if (requestOtpError != null) throw requestOtpError!;
    return nextOtpId;
  }

  @override
  Future<HyttaHubAuthUser?> signInWithOtp(String otpId, String code) async {
    verifiedAttempts.add((otpId, code));
    if (signInWithOtpError != null) throw signInWithOtpError!;
    currentUser = HyttaHubAuthUser(
      email: requestedEmails.isNotEmpty ? requestedEmails.last : 'user@example.com',
      emailVerified: true,
      uid: 'uid-otp-1',
    );
    return currentUser;
  }

  @override
  Future<HyttaHubAuthUser?> signInWithEmailAndPassword(String email, String password) =>
      throw UnimplementedError();

  @override
  Future<HyttaHubAuthUser?> createUserWithEmailAndPassword(String email, String password) =>
      throw UnimplementedError();

  @override
  Future<void> signOut() async {
    currentUser = null;
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {}

  @override
  Future<void> deleteAccount() async {
    currentUser = null;
  }

  @override
  Future<void> sendEmailVerification() async {}
}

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

void main() {
  group('AuthBloc OTP flow', () {
    late _FakeOtpAuth fakeAuth;

    setUp(() {
      fakeAuth = _FakeOtpAuth();
    });

    blocTest<AuthBloc, AuthBlocState>(
      'otpRequest transitions to submittingOtpRequest then otpCodeSent',
      build: () => AuthBloc(auth: fakeAuth),
      act: (bloc) => bloc.add(
        AuthBlocEvent(
          otpRequest: AuthBlocEvent_OtpRequest(email: 'alice@example.com'),
        ),
      ),
      expect: () => [
        predicate<AuthBlocState>(
          (s) => s.authState == AuthState.submittingOtpRequest && !s.otpPending,
        ),
        predicate<AuthBlocState>(
          (s) =>
              s.authState == AuthState.otpCodeSent &&
              s.email == 'alice@example.com' &&
              s.otpId == 'otp-id-1' &&
              s.otpPending,
        ),
      ],
      verify: (_) {
        expect(fakeAuth.requestedEmails, ['alice@example.com']);
      },
    );

    blocTest<AuthBloc, AuthBlocState>(
      'otpRequest with empty otpId (anti-enumeration) still sets otpPending=true',
      build: () {
        fakeAuth.nextOtpId = '';
        return AuthBloc(auth: fakeAuth);
      },
      act: (bloc) => bloc.add(
        AuthBlocEvent(
          otpRequest: AuthBlocEvent_OtpRequest(email: 'unknown@example.com'),
        ),
      ),
      expect: () => [
        predicate<AuthBlocState>(
          (s) => s.authState == AuthState.submittingOtpRequest,
        ),
        predicate<AuthBlocState>(
          (s) =>
              s.authState == AuthState.otpCodeSent &&
              s.email == 'unknown@example.com' &&
              s.otpId.isEmpty &&
              s.otpPending,
        ),
      ],
    );

    blocTest<AuthBloc, AuthBlocState>(
      'otpVerify success transitions to authenticated and clears otpId/otpPending',
      build: () => AuthBloc(auth: fakeAuth),
      act: (bloc) async {
        bloc.add(
          AuthBlocEvent(
            otpRequest: AuthBlocEvent_OtpRequest(email: 'alice@example.com'),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 10));
        bloc.add(
          AuthBlocEvent(
            otpVerify: AuthBlocEvent_OtpVerify(
              email: 'alice@example.com',
              otpId: 'otp-id-1',
              code: '12345678',
            ),
          ),
        );
      },
      wait: const Duration(milliseconds: 1200),
      expect: () => [
        predicate<AuthBlocState>(
          (s) => s.authState == AuthState.submittingOtpRequest,
        ),
        predicate<AuthBlocState>(
          (s) => s.authState == AuthState.otpCodeSent && s.otpPending,
        ),
        predicate<AuthBlocState>(
          (s) => s.authState == AuthState.authenticating && s.otpPending,
        ),
        predicate<AuthBlocState>(
          (s) =>
              s.authState == AuthState.loginSuccess &&
              s.email == 'alice@example.com' &&
              s.uid == 'uid-otp-1' &&
              s.otpId.isEmpty &&
              !s.otpPending,
        ),
        predicate<AuthBlocState>(
          (s) =>
              s.authState == AuthState.authenticated &&
              s.email == 'alice@example.com' &&
              s.uid == 'uid-otp-1' &&
              s.otpId.isEmpty &&
              !s.otpPending,
        ),
      ],
      verify: (_) {
        expect(fakeAuth.verifiedAttempts, [('otp-id-1', '12345678')]);
      },
    );

    blocTest<AuthBloc, AuthBlocState>(
      'otpVerify error preserves email, otpId, and otpPending so user stays on Step 2',
      build: () {
        fakeAuth.signInWithOtpError = Exception('bad code');
        return AuthBloc(auth: fakeAuth);
      },
      act: (bloc) async {
        bloc.add(
          AuthBlocEvent(
            otpRequest: AuthBlocEvent_OtpRequest(email: 'alice@example.com'),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 10));
        bloc.add(
          AuthBlocEvent(
            otpVerify: AuthBlocEvent_OtpVerify(
              email: 'alice@example.com',
              otpId: 'otp-id-1',
              code: '00000000',
            ),
          ),
        );
      },
      expect: () => [
        predicate<AuthBlocState>(
          (s) => s.authState == AuthState.submittingOtpRequest,
        ),
        predicate<AuthBlocState>(
          (s) => s.authState == AuthState.otpCodeSent && s.otpId == 'otp-id-1',
        ),
        predicate<AuthBlocState>(
          (s) => s.authState == AuthState.authenticating && s.otpPending,
        ),
        predicate<AuthBlocState>(
          (s) =>
              s.authState == AuthState.authenticationError &&
              s.email == 'alice@example.com' &&
              s.otpId == 'otp-id-1' &&
              s.otpPending &&
              s.errorMessage.contains('bad code'),
        ),
      ],
    );

    blocTest<AuthBloc, AuthBlocState>(
      'resend updates otpId and otpCancel clears pending OTP state',
      build: () => AuthBloc(auth: fakeAuth),
      act: (bloc) async {
        bloc.add(
          AuthBlocEvent(
            otpRequest: AuthBlocEvent_OtpRequest(email: 'alice@example.com'),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 10));
        fakeAuth.nextOtpId = 'otp-id-2';
        bloc.add(
          AuthBlocEvent(
            otpRequest: AuthBlocEvent_OtpRequest(email: 'alice@example.com'),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 10));
        bloc.add(AuthBlocEvent(otpCancel: AuthBlocEvent_OtpCancel()));
      },
      expect: () => [
        predicate<AuthBlocState>(
          (s) => s.authState == AuthState.submittingOtpRequest,
        ),
        predicate<AuthBlocState>(
          (s) => s.authState == AuthState.otpCodeSent && s.otpId == 'otp-id-1',
        ),
        predicate<AuthBlocState>(
          (s) =>
              s.authState == AuthState.submittingOtpRequest &&
              s.otpId == 'otp-id-1' &&
              s.otpPending,
        ),
        predicate<AuthBlocState>(
          (s) =>
              s.authState == AuthState.otpCodeSent &&
              s.otpId == 'otp-id-2' &&
              s.otpPending,
        ),
        predicate<AuthBlocState>(
          (s) =>
              s.authState == AuthState.unauthenticated &&
              s.email.isEmpty &&
              s.otpId.isEmpty &&
              !s.otpPending,
        ),
      ],
    );
  });

  group('PlatformCubit authMode propagation', () {
    test('setImplementation updates HyttaHubOptions.implementation.authMode', () async {
      HydratedBloc.storage = _MemStorage();

      PersistenceRegistry.registerImplementation(
        HyttaHubImplementationDescriptor(
          id: 'test_pb_pw',
          name: 'Test PB Password',
          type: StorageEnum.cloud,
          authMode: AuthModeEnum.password,
        ),
      );
      PersistenceRegistry.registerImplementation(
        HyttaHubImplementationDescriptor(
          id: 'test_pb_otp',
          name: 'Test PB OTP',
          type: StorageEnum.cloud,
          authMode: AuthModeEnum.otp,
        ),
      );

      HyttaHubOptions.implementation = HyttaHubImplementation(
        storage: StorageEnum.cloud,
        implementationId: 'test_pb_pw',
        authMode: AuthModeEnum.password,
        cloudRootCollection: 'test_app',
      );

      final cubit = PlatformCubit('test_app');
      await cubit.setImplementation('test_pb_otp');
      expect(HyttaHubOptions.implementation!.authMode, AuthModeEnum.otp);
      expect(HyttaHubOptions.implementation!.implementationId, 'test_pb_otp');

      await cubit.setImplementation('test_pb_pw');
      expect(HyttaHubOptions.implementation!.authMode, AuthModeEnum.password);
      await cubit.close();
    });
  });
}
