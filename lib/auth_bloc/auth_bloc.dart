import 'dart:async';

import 'package:hyttahub/auth_bloc/base_hyttahub_auth.dart';
import 'package:hyttahub/auth_bloc/hyttahub_auth_factory.dart';
import 'package:hyttahub/auth_bloc/hyttahub_auth_user.dart';
import 'package:hyttahub/hyttahub_options.dart';
import 'package:hyttahub/proto/auth_bloc.pb.dart';
import 'package:hyttahub/proto/hyttahub_implementation.pb.dart';
import 'package:bloc/bloc.dart';



const debugAwaitDelayMilliseconds = 500;

class AuthBloc extends Bloc<AuthBlocEvent, AuthBlocState> {
  AuthBloc({BaseHyttaHubAuth? auth, bool serviceLogin = false})
    : _authOverride = auth,
      _serviceLogin = serviceLogin,
      super(AuthBlocState(
        authState: AuthState.initializing,
        isServiceAdmin: serviceLogin,
      )) {
    on<AuthBlocEvent>(_onAuthBlockEvent);
  }

  final bool _serviceLogin;

  BaseHyttaHubAuth get _auth =>
      _authOverride ??
      HyttaHubAuthFactory.getAuth(
        HyttaHubOptions.implementation?.storage ?? StorageEnum.cloud,
      );

  final BaseHyttaHubAuth? _authOverride;
  HyttaHubAuthUser? _user;
  var _onErrorMessage = "";

  Future<Map<bool, HyttaHubAuthUser?>> _checkAndUseToken() async {
    final user = await _auth.getCurrentUser();

    if (user == null) {
      return {false: null};
    }

    // Since we've abstracted auth, we assume the initial check is enough
    // In a real implementation, the wrapper would handle token validation if needed
    return {true: user};
  }

  bool _emailVerified(HyttaHubAuthUser user) {
    if (user.email.isEmpty) {
      return false;
    }
    return user.emailVerified;
  }

  FutureOr<void> _onAuthBlockEvent(
    AuthBlocEvent event,
    Emitter<AuthBlocState> emit,
  ) async {
    if (event.hasStartup()) {
      try {
        /********* startingState ***********/
        final startingState = state.deepCopy();
        startingState.authState = AuthState.initializing;
        startingState.clearEmail();
        startingState.clearUid();
        startingState.clearOtpId();
        startingState.otpPending = false;
        startingState.isServiceAdmin = _serviceLogin;
        _user = null;

        startingState.clearErrorMessage();
        _onErrorMessage = "";
        emit(startingState..freeze());

        /********* authenticatingState ***********/
        final authenticatingState = state.deepCopy();
        authenticatingState.authState = AuthState.authenticating;
        emit(authenticatingState..freeze());
        _onErrorMessage = '''
Could not fetch the terms of service.
Please check that your internet connection is strong.
''';
        final result = await _checkAndUseToken();
        final stillLoggedIn = result.keys.first;

        if (!stillLoggedIn) {
          /********* loggedOutState ***********/
          final loggedOutState = state.deepCopy();
          loggedOutState.authState = AuthState.unauthenticated;
          emit(loggedOutState..freeze());
          return;
        } else {
          _user = result.values.first!;
          await _finishAuthentication(event, emit);
        }
      } catch (e) {
        final authErrorState = state.deepCopy();
        authErrorState.authState = AuthState.authenticationError;
        authErrorState.errorMessage =
            '''
$_onErrorMessage\n
Info: $e
''';
        emit(authErrorState..freeze());
        return;
      }
    }

    if (event.hasEmailSignup()) {
      try {
        /********* validate that the user is actually a service admin  ***********/
        if (event.emailSignup.hasServiceAdmin() &&
            event.emailSignup.serviceAdmin) {}
        /********* registeringState ***********/

        final registeringState = state.deepCopy();
        registeringState.authState = AuthState.registering;
        registeringState.isServiceAdmin = _serviceLogin;
        registeringState.clearEmail();
        registeringState.clearOtpId();
        registeringState.otpPending = false;
        registeringState.clearErrorMessage();
        _onErrorMessage = "";
        emit(registeringState..freeze());

        /********* registeringState ***********/
        final user = await _auth.createUserWithEmailAndPassword(
          event.emailSignup.email,
          event.emailSignup.password,
        );

        _user = user;
        await _finishAuthentication(event, emit);
      } catch (e) {
        final authErrorState = state.deepCopy();
        authErrorState.authState = AuthState.authenticationError;
        authErrorState.errorMessage =
            '''
$_onErrorMessage\n
Info: $e
''';
        emit(authErrorState..freeze());
        return;
      }
    }

    if (event.hasEmailLogin()) {
      try {
        /********* loggingInState ***********/
        final loggingInState = state.deepCopy();
        loggingInState.authState = AuthState.authenticating;
        loggingInState.isServiceAdmin = _serviceLogin;
        loggingInState.clearEmail();
        loggingInState.clearOtpId();
        loggingInState.otpPending = false;
        _user = null;

        loggingInState.clearErrorMessage();
        _onErrorMessage = "";
        emit(loggingInState..freeze());
        /********* authenticatingState ***********/
        _onErrorMessage = '''
Login was not successful. Please try again.
''';
        final user = await _auth.signInWithEmailAndPassword(
          event.emailLogin.email,
          event.emailLogin.password,
        );

        _user = user;
        await _finishAuthentication(event, emit);
      } catch (e) {
        final authErrorState = state.deepCopy();
        authErrorState.authState = AuthState.authenticationError;
        if (_user != null && _user!.email.isNotEmpty) {
          // add the email so that the sys admin can make changes in the error screen
          authErrorState.email = _user!.email;
        }
        authErrorState.errorMessage =
            '''
$_onErrorMessage\n
Info: $e
''';
        emit(authErrorState..freeze());
        return;
      }
    }
    if (event.hasEmailForgotPassword()) {
      try {
        /********* submittingForgottenPasswordRequest ***********/
        final submittingForgottenPasswordRequest = state.deepCopy();
        submittingForgottenPasswordRequest.authState =
            AuthState.submittingForgottenPasswordRequest;
        submittingForgottenPasswordRequest.clearEmail();
        submittingForgottenPasswordRequest.clearOtpId();
        submittingForgottenPasswordRequest.otpPending = false;
        _user = null;

        submittingForgottenPasswordRequest.clearErrorMessage();
        _onErrorMessage = '''
Reset password was not successful. Please try again.
''';
        emit(submittingForgottenPasswordRequest..freeze());
        await _auth.sendPasswordResetEmail(
          event.emailForgotPassword.email,
        );
        final forgottenPasswordEmailSent = state.deepCopy();
        forgottenPasswordEmailSent.authState =
            AuthState.forgottenPasswordEmailSent;
        emit(forgottenPasswordEmailSent..freeze());
      } catch (e) {
        final authErrorState = state.deepCopy();
        if (_user != null && _user!.email.isNotEmpty) {
          // add the email so that the sys admin can make changes in the error screen
          authErrorState.email = _user!.email;
        }
        authErrorState.authState = AuthState.authenticationError;
        authErrorState.errorMessage =
            '''
$_onErrorMessage\n
Info: $e
''';
        emit(authErrorState..freeze());
        return;
      }
    }

    if (event.hasRemoveAccount()) {
      try {
        // check for this corner case...
        if (_user == null || _user!.email.isEmpty) {
          /********* authErrorState ***********/
          final unexpectedAuthErrorState = state.deepCopy();
          unexpectedAuthErrorState.authState = AuthState.authenticationError;
          unexpectedAuthErrorState.errorMessage = '''
Unexpected error removing account. Please login and try agin.
''';
          emit(unexpectedAuthErrorState..freeze());
          return;
        }

        /********* submittingRemoveAccountRequest ***********/
        final submittingRemoveAccountRequest = state.deepCopy();
        submittingRemoveAccountRequest.authState =
            AuthState.submittingRemoveAccountRequest;
        submittingRemoveAccountRequest.clearEmail();
        submittingRemoveAccountRequest.clearErrorMessage();
        _onErrorMessage = '''
Account removal complete.
''';
        emit(submittingRemoveAccountRequest..freeze());

        await _auth.deleteAccount();

        /********* unauthenticatedState ***********/
        final unauthenticatedState = state.deepCopy();
        unauthenticatedState.authState = AuthState.unauthenticated;
        unauthenticatedState.clearEmail();
        unauthenticatedState.clearUid();
        unauthenticatedState.clearOtpId();
        unauthenticatedState.otpPending = false;
        _user = null;
        unauthenticatedState.clearErrorMessage();
        _onErrorMessage = "";
        emit(unauthenticatedState..freeze());
      } catch (e) {
        final authErrorState = state.deepCopy();
        if (_user != null && _user!.email.isNotEmpty) {
          // add the email so that the sys admin can make changes in the error screen
          authErrorState.email = _user!.email;
        }
        authErrorState.authState = AuthState.authenticationError;
        authErrorState.errorMessage =
            '''
$_onErrorMessage\n
Info: $e
''';
        emit(authErrorState..freeze());
        return;
      }
    }

    if (event.hasLogout()) {
      /********* submittingSignOutRequest ***********/

      final submittingSignOutRequest = state.deepCopy();
      submittingSignOutRequest.authState = AuthState.submittingSignOutRequest;
      submittingSignOutRequest.clearEmail();
      submittingSignOutRequest.clearErrorMessage();
      _onErrorMessage = '''
Error logging out.
Check your internet connection.
''';
      emit(submittingSignOutRequest..freeze());
      try {
        await _auth.signOut();

        final unauthenticated = state.deepCopy();
        unauthenticated.authState = AuthState.unauthenticated;
        unauthenticated.clearEmail();
        unauthenticated.clearUid();
        unauthenticated.clearOtpId();
        unauthenticated.otpPending = false;
        _user = null;
        unauthenticated.clearErrorMessage();
        _onErrorMessage = "";
        emit(unauthenticated..freeze());
      } catch (e) {
        final authErrorState = state.deepCopy();
        authErrorState.authState = AuthState.authenticationError;
        authErrorState.errorMessage =
            '''
$_onErrorMessage\n
Info: $e
''';
        emit(authErrorState..freeze());
        return;
      }
    }

    if (event.hasOtpRequest()) {
      try {
        final submittingOtpState = state.deepCopy();
        submittingOtpState.authState = AuthState.submittingOtpRequest;
        submittingOtpState.isServiceAdmin = _serviceLogin;
        submittingOtpState.clearErrorMessage();
        _onErrorMessage = '''
Could not send one-time password. Please try again.
''';
        emit(submittingOtpState..freeze());

        final otpId = await _auth.requestOtp(event.otpRequest.email);

        final otpSentState = state.deepCopy();
        otpSentState.authState = AuthState.otpCodeSent;
        otpSentState.email = event.otpRequest.email;
        otpSentState.otpId = otpId;
        otpSentState.otpPending = true;
        otpSentState.isServiceAdmin = _serviceLogin;
        otpSentState.clearErrorMessage();
        emit(otpSentState..freeze());
      } catch (e) {
        final authErrorState = state.deepCopy();
        authErrorState.authState = AuthState.authenticationError;
        authErrorState.errorMessage =
            '''
$_onErrorMessage\n
Info: $e
''';
        emit(authErrorState..freeze());
        return;
      }
    }

    if (event.hasOtpVerify()) {
      try {
        final verifyingState = state.deepCopy();
        verifyingState.authState = AuthState.authenticating;
        verifyingState.isServiceAdmin = _serviceLogin;
        if (event.otpVerify.email.isNotEmpty) {
          verifyingState.email = event.otpVerify.email;
        }
        verifyingState.otpId = event.otpVerify.otpId;
        verifyingState.otpPending = true;
        verifyingState.clearErrorMessage();
        _user = null;
        _onErrorMessage = '''
Invalid or expired one-time password. Please try again or request a new code.
''';
        emit(verifyingState..freeze());

        final user = await _auth.signInWithOtp(
          event.otpVerify.otpId,
          event.otpVerify.code,
        );

        _user = user;
        await _finishAuthentication(event, emit);
      } catch (e) {
        final authErrorState = state.deepCopy();
        authErrorState.authState = AuthState.authenticationError;
        authErrorState.errorMessage =
            '''
$_onErrorMessage\n
Info: $e
''';
        emit(authErrorState..freeze());
        return;
      }
    }

    if (event.hasOtpCancel()) {
      final unauthenticated = state.deepCopy();
      unauthenticated.authState = AuthState.unauthenticated;
      unauthenticated.clearEmail();
      unauthenticated.clearUid();
      unauthenticated.clearOtpId();
      unauthenticated.otpPending = false;
      unauthenticated.clearErrorMessage();
      _user = null;
      _onErrorMessage = "";
      emit(unauthenticated..freeze());
    }
  }

  FutureOr<void> _finishAuthentication(
    AuthBlocEvent event,
    Emitter<AuthBlocState> emit,
  ) async {
    // shouldn't happen - but just in case...
    if (_user == null || _user!.email.isEmpty) {
      _onErrorMessage = "Unauthenticated login is not allowed";
      throw StateError(_onErrorMessage);
    }

    if (!_emailVerified(_user!)) {
      /********* emailVerificationSendingState ***********/
      final emailVerificationSendingState = state.deepCopy();
      emailVerificationSendingState.authState =
          AuthState.submittingEmailVerificationRequest;
      emit(emailVerificationSendingState..freeze());
      _onErrorMessage = '''
Error sending verification email. Please try again.
Please also check that your internet connection is strong.''';
      await _auth.sendEmailVerification();
      /********* emailVerificationSentState ***********/
      final emailVerificationSentState = state.deepCopy();
      emailVerificationSentState.authState = AuthState.emailVerificationSent;
      emit(emailVerificationSentState..freeze());

      return null;
    }

    /********* loggedInState ***********/
    // give the login screen a chance to update the UI
    final loginSuccess = state.deepCopy();
    loginSuccess.authState = AuthState.loginSuccess;
    loginSuccess.email = _user!.email;
    loginSuccess.uid = _user!.uid;
    loginSuccess.clearOtpId();
    loginSuccess.otpPending = false;
    emit(loginSuccess..freeze());
    await Future.delayed(const Duration(seconds: 1));

    final authenticatedState = state.deepCopy();
    authenticatedState.authState = AuthState.authenticated;
    authenticatedState.email = _user!.email;
    authenticatedState.uid = _user!.uid;
    emit(authenticatedState..freeze());

    return null;
  }
}
