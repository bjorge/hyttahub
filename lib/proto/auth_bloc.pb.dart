// This is a generated file - do not edit.
//
// Generated from auth_bloc.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'auth_bloc.pbenum.dart';

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

export 'auth_bloc.pbenum.dart';

class AuthBlocState extends $pb.GeneratedMessage {
  factory AuthBlocState({
    AuthState? authState,
    $core.String? email,
    $core.String? errorMessage,
    $core.bool? isServiceAdmin,
    $core.String? uid,
    $core.String? otpId,
    $core.bool? otpPending,
  }) {
    final result = AuthBlocState._();
    if (authState != null) result.authState = authState;
    if (email != null) result.email = email;
    if (errorMessage != null) result.errorMessage = errorMessage;
    if (isServiceAdmin != null) result.isServiceAdmin = isServiceAdmin;
    if (uid != null) result.uid = uid;
    if (otpId != null) result.otpId = otpId;
    if (otpPending != null) result.otpPending = otpPending;
    return result;
  }

  AuthBlocState._();

  factory AuthBlocState.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AuthBlocState()..mergeFromBuffer(data, registry);
  factory AuthBlocState.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AuthBlocState()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AuthBlocState',
      createEmptyInstance: AuthBlocState.$_createMessage)
    ..aE<AuthState>(1, _omitFieldNames ? '' : 'authState',
        protoName: 'authState', enumValues: AuthState.values)
    ..aOS(2, _omitFieldNames ? '' : 'email')
    ..aOS(3, _omitFieldNames ? '' : 'errorMessage', protoName: 'errorMessage')
    ..aOB(4, _omitFieldNames ? '' : 'isServiceAdmin',
        protoName: 'isServiceAdmin')
    ..aOS(5, _omitFieldNames ? '' : 'uid')
    ..aOS(6, _omitFieldNames ? '' : 'otpId', protoName: 'otpId')
    ..aOB(7, _omitFieldNames ? '' : 'otpPending', protoName: 'otpPending')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AuthBlocState clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AuthBlocState copyWith(void Function(AuthBlocState) updates) =>
      super.copyWith((message) => updates(message as AuthBlocState))
          as AuthBlocState;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use AuthBlocState() / AuthBlocState.new instead')
  static AuthBlocState create() => AuthBlocState._();
  static $pb.GeneratedMessage $_createMessage() => AuthBlocState._();
  @$core.override
  AuthBlocState createEmptyInstance() => AuthBlocState._();
  @$core.pragma('dart2js:noInline')
  static AuthBlocState getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<AuthBlocState>(
          AuthBlocState.$_createMessage);
  static AuthBlocState? _defaultInstance;

  @$pb.TagNumber(1)
  AuthState get authState => $_getN(0);
  @$pb.TagNumber(1)
  set authState(AuthState value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasAuthState() => $_has(0);
  @$pb.TagNumber(1)
  void clearAuthState() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get email => $_getSZ(1);
  @$pb.TagNumber(2)
  set email($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasEmail() => $_has(1);
  @$pb.TagNumber(2)
  void clearEmail() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get errorMessage => $_getSZ(2);
  @$pb.TagNumber(3)
  set errorMessage($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasErrorMessage() => $_has(2);
  @$pb.TagNumber(3)
  void clearErrorMessage() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get isServiceAdmin => $_getBF(3);
  @$pb.TagNumber(4)
  set isServiceAdmin($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasIsServiceAdmin() => $_has(3);
  @$pb.TagNumber(4)
  void clearIsServiceAdmin() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get uid => $_getSZ(4);
  @$pb.TagNumber(5)
  set uid($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasUid() => $_has(4);
  @$pb.TagNumber(5)
  void clearUid() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get otpId => $_getSZ(5);
  @$pb.TagNumber(6)
  set otpId($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasOtpId() => $_has(5);
  @$pb.TagNumber(6)
  void clearOtpId() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.bool get otpPending => $_getBF(6);
  @$pb.TagNumber(7)
  set otpPending($core.bool value) => $_setBool(6, value);
  @$pb.TagNumber(7)
  $core.bool hasOtpPending() => $_has(6);
  @$pb.TagNumber(7)
  void clearOtpPending() => $_clearField(7);
}

class AuthBlocEvent_AppStartup extends $pb.GeneratedMessage {
  factory AuthBlocEvent_AppStartup() => AuthBlocEvent_AppStartup._();

  AuthBlocEvent_AppStartup._();

  factory AuthBlocEvent_AppStartup.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AuthBlocEvent_AppStartup()..mergeFromBuffer(data, registry);
  factory AuthBlocEvent_AppStartup.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AuthBlocEvent_AppStartup()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AuthBlocEvent.AppStartup',
      createEmptyInstance: AuthBlocEvent_AppStartup.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AuthBlocEvent_AppStartup clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AuthBlocEvent_AppStartup copyWith(
          void Function(AuthBlocEvent_AppStartup) updates) =>
      super.copyWith((message) => updates(message as AuthBlocEvent_AppStartup))
          as AuthBlocEvent_AppStartup;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use AuthBlocEvent_AppStartup() / AuthBlocEvent_AppStartup.new instead')
  static AuthBlocEvent_AppStartup create() => AuthBlocEvent_AppStartup._();
  static $pb.GeneratedMessage $_createMessage() => AuthBlocEvent_AppStartup._();
  @$core.override
  AuthBlocEvent_AppStartup createEmptyInstance() =>
      AuthBlocEvent_AppStartup._();
  @$core.pragma('dart2js:noInline')
  static AuthBlocEvent_AppStartup getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AuthBlocEvent_AppStartup>(
          AuthBlocEvent_AppStartup.$_createMessage);
  static AuthBlocEvent_AppStartup? _defaultInstance;
}

class AuthBlocEvent_EmailLogin extends $pb.GeneratedMessage {
  factory AuthBlocEvent_EmailLogin({
    $core.String? email,
    $core.String? password,
    $core.String? language,
    $core.bool? serviceAdmin,
  }) {
    final result = AuthBlocEvent_EmailLogin._();
    if (email != null) result.email = email;
    if (password != null) result.password = password;
    if (language != null) result.language = language;
    if (serviceAdmin != null) result.serviceAdmin = serviceAdmin;
    return result;
  }

  AuthBlocEvent_EmailLogin._();

  factory AuthBlocEvent_EmailLogin.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AuthBlocEvent_EmailLogin()..mergeFromBuffer(data, registry);
  factory AuthBlocEvent_EmailLogin.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AuthBlocEvent_EmailLogin()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AuthBlocEvent.EmailLogin',
      createEmptyInstance: AuthBlocEvent_EmailLogin.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'email')
    ..aOS(2, _omitFieldNames ? '' : 'password')
    ..aOS(3, _omitFieldNames ? '' : 'language')
    ..aOB(4, _omitFieldNames ? '' : 'serviceAdmin', protoName: 'serviceAdmin')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AuthBlocEvent_EmailLogin clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AuthBlocEvent_EmailLogin copyWith(
          void Function(AuthBlocEvent_EmailLogin) updates) =>
      super.copyWith((message) => updates(message as AuthBlocEvent_EmailLogin))
          as AuthBlocEvent_EmailLogin;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use AuthBlocEvent_EmailLogin() / AuthBlocEvent_EmailLogin.new instead')
  static AuthBlocEvent_EmailLogin create() => AuthBlocEvent_EmailLogin._();
  static $pb.GeneratedMessage $_createMessage() => AuthBlocEvent_EmailLogin._();
  @$core.override
  AuthBlocEvent_EmailLogin createEmptyInstance() =>
      AuthBlocEvent_EmailLogin._();
  @$core.pragma('dart2js:noInline')
  static AuthBlocEvent_EmailLogin getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AuthBlocEvent_EmailLogin>(
          AuthBlocEvent_EmailLogin.$_createMessage);
  static AuthBlocEvent_EmailLogin? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get email => $_getSZ(0);
  @$pb.TagNumber(1)
  set email($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEmail() => $_has(0);
  @$pb.TagNumber(1)
  void clearEmail() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get password => $_getSZ(1);
  @$pb.TagNumber(2)
  set password($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPassword() => $_has(1);
  @$pb.TagNumber(2)
  void clearPassword() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get language => $_getSZ(2);
  @$pb.TagNumber(3)
  set language($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasLanguage() => $_has(2);
  @$pb.TagNumber(3)
  void clearLanguage() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get serviceAdmin => $_getBF(3);
  @$pb.TagNumber(4)
  set serviceAdmin($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasServiceAdmin() => $_has(3);
  @$pb.TagNumber(4)
  void clearServiceAdmin() => $_clearField(4);
}

class AuthBlocEvent_EmailSignup extends $pb.GeneratedMessage {
  factory AuthBlocEvent_EmailSignup({
    $core.String? email,
    $core.String? password,
    $core.int? termsVersion,
    $core.int? privacyVersion,
    $core.String? language,
    $core.bool? serviceAdmin,
  }) {
    final result = AuthBlocEvent_EmailSignup._();
    if (email != null) result.email = email;
    if (password != null) result.password = password;
    if (termsVersion != null) result.termsVersion = termsVersion;
    if (privacyVersion != null) result.privacyVersion = privacyVersion;
    if (language != null) result.language = language;
    if (serviceAdmin != null) result.serviceAdmin = serviceAdmin;
    return result;
  }

  AuthBlocEvent_EmailSignup._();

  factory AuthBlocEvent_EmailSignup.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AuthBlocEvent_EmailSignup()..mergeFromBuffer(data, registry);
  factory AuthBlocEvent_EmailSignup.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AuthBlocEvent_EmailSignup()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AuthBlocEvent.EmailSignup',
      createEmptyInstance: AuthBlocEvent_EmailSignup.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'email')
    ..aOS(2, _omitFieldNames ? '' : 'password')
    ..aI(4, _omitFieldNames ? '' : 'termsVersion', protoName: 'termsVersion')
    ..aI(6, _omitFieldNames ? '' : 'privacyVersion',
        protoName: 'privacyVersion')
    ..aOS(7, _omitFieldNames ? '' : 'language')
    ..aOB(8, _omitFieldNames ? '' : 'serviceAdmin', protoName: 'serviceAdmin')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AuthBlocEvent_EmailSignup clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AuthBlocEvent_EmailSignup copyWith(
          void Function(AuthBlocEvent_EmailSignup) updates) =>
      super.copyWith((message) => updates(message as AuthBlocEvent_EmailSignup))
          as AuthBlocEvent_EmailSignup;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use AuthBlocEvent_EmailSignup() / AuthBlocEvent_EmailSignup.new instead')
  static AuthBlocEvent_EmailSignup create() => AuthBlocEvent_EmailSignup._();
  static $pb.GeneratedMessage $_createMessage() =>
      AuthBlocEvent_EmailSignup._();
  @$core.override
  AuthBlocEvent_EmailSignup createEmptyInstance() =>
      AuthBlocEvent_EmailSignup._();
  @$core.pragma('dart2js:noInline')
  static AuthBlocEvent_EmailSignup getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AuthBlocEvent_EmailSignup>(
          AuthBlocEvent_EmailSignup.$_createMessage);
  static AuthBlocEvent_EmailSignup? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get email => $_getSZ(0);
  @$pb.TagNumber(1)
  set email($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEmail() => $_has(0);
  @$pb.TagNumber(1)
  void clearEmail() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get password => $_getSZ(1);
  @$pb.TagNumber(2)
  set password($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPassword() => $_has(1);
  @$pb.TagNumber(2)
  void clearPassword() => $_clearField(2);

  /// string terms = 3;
  @$pb.TagNumber(4)
  $core.int get termsVersion => $_getIZ(2);
  @$pb.TagNumber(4)
  set termsVersion($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(4)
  $core.bool hasTermsVersion() => $_has(2);
  @$pb.TagNumber(4)
  void clearTermsVersion() => $_clearField(4);

  /// string privacy = 5;
  @$pb.TagNumber(6)
  $core.int get privacyVersion => $_getIZ(3);
  @$pb.TagNumber(6)
  set privacyVersion($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(6)
  $core.bool hasPrivacyVersion() => $_has(3);
  @$pb.TagNumber(6)
  void clearPrivacyVersion() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get language => $_getSZ(4);
  @$pb.TagNumber(7)
  set language($core.String value) => $_setString(4, value);
  @$pb.TagNumber(7)
  $core.bool hasLanguage() => $_has(4);
  @$pb.TagNumber(7)
  void clearLanguage() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.bool get serviceAdmin => $_getBF(5);
  @$pb.TagNumber(8)
  set serviceAdmin($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(8)
  $core.bool hasServiceAdmin() => $_has(5);
  @$pb.TagNumber(8)
  void clearServiceAdmin() => $_clearField(8);
}

class AuthBlocEvent_EmailForgotPassword extends $pb.GeneratedMessage {
  factory AuthBlocEvent_EmailForgotPassword({
    $core.String? email,
    $core.String? language,
  }) {
    final result = AuthBlocEvent_EmailForgotPassword._();
    if (email != null) result.email = email;
    if (language != null) result.language = language;
    return result;
  }

  AuthBlocEvent_EmailForgotPassword._();

  factory AuthBlocEvent_EmailForgotPassword.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AuthBlocEvent_EmailForgotPassword()..mergeFromBuffer(data, registry);
  factory AuthBlocEvent_EmailForgotPassword.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AuthBlocEvent_EmailForgotPassword()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AuthBlocEvent.EmailForgotPassword',
      createEmptyInstance: AuthBlocEvent_EmailForgotPassword.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'email')
    ..aOS(2, _omitFieldNames ? '' : 'language')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AuthBlocEvent_EmailForgotPassword clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AuthBlocEvent_EmailForgotPassword copyWith(
          void Function(AuthBlocEvent_EmailForgotPassword) updates) =>
      super.copyWith((message) =>
              updates(message as AuthBlocEvent_EmailForgotPassword))
          as AuthBlocEvent_EmailForgotPassword;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use AuthBlocEvent_EmailForgotPassword() / AuthBlocEvent_EmailForgotPassword.new instead')
  static AuthBlocEvent_EmailForgotPassword create() =>
      AuthBlocEvent_EmailForgotPassword._();
  static $pb.GeneratedMessage $_createMessage() =>
      AuthBlocEvent_EmailForgotPassword._();
  @$core.override
  AuthBlocEvent_EmailForgotPassword createEmptyInstance() =>
      AuthBlocEvent_EmailForgotPassword._();
  @$core.pragma('dart2js:noInline')
  static AuthBlocEvent_EmailForgotPassword getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AuthBlocEvent_EmailForgotPassword>(
          AuthBlocEvent_EmailForgotPassword.$_createMessage);
  static AuthBlocEvent_EmailForgotPassword? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get email => $_getSZ(0);
  @$pb.TagNumber(1)
  set email($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEmail() => $_has(0);
  @$pb.TagNumber(1)
  void clearEmail() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get language => $_getSZ(1);
  @$pb.TagNumber(2)
  set language($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLanguage() => $_has(1);
  @$pb.TagNumber(2)
  void clearLanguage() => $_clearField(2);
}

class AuthBlocEvent_Logout extends $pb.GeneratedMessage {
  factory AuthBlocEvent_Logout() => AuthBlocEvent_Logout._();

  AuthBlocEvent_Logout._();

  factory AuthBlocEvent_Logout.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AuthBlocEvent_Logout()..mergeFromBuffer(data, registry);
  factory AuthBlocEvent_Logout.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AuthBlocEvent_Logout()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AuthBlocEvent.Logout',
      createEmptyInstance: AuthBlocEvent_Logout.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AuthBlocEvent_Logout clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AuthBlocEvent_Logout copyWith(void Function(AuthBlocEvent_Logout) updates) =>
      super.copyWith((message) => updates(message as AuthBlocEvent_Logout))
          as AuthBlocEvent_Logout;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use AuthBlocEvent_Logout() / AuthBlocEvent_Logout.new instead')
  static AuthBlocEvent_Logout create() => AuthBlocEvent_Logout._();
  static $pb.GeneratedMessage $_createMessage() => AuthBlocEvent_Logout._();
  @$core.override
  AuthBlocEvent_Logout createEmptyInstance() => AuthBlocEvent_Logout._();
  @$core.pragma('dart2js:noInline')
  static AuthBlocEvent_Logout getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AuthBlocEvent_Logout>(
          AuthBlocEvent_Logout.$_createMessage);
  static AuthBlocEvent_Logout? _defaultInstance;
}

class AuthBlocEvent_RemoveAccount extends $pb.GeneratedMessage {
  factory AuthBlocEvent_RemoveAccount() => AuthBlocEvent_RemoveAccount._();

  AuthBlocEvent_RemoveAccount._();

  factory AuthBlocEvent_RemoveAccount.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AuthBlocEvent_RemoveAccount()..mergeFromBuffer(data, registry);
  factory AuthBlocEvent_RemoveAccount.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AuthBlocEvent_RemoveAccount()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AuthBlocEvent.RemoveAccount',
      createEmptyInstance: AuthBlocEvent_RemoveAccount.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AuthBlocEvent_RemoveAccount clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AuthBlocEvent_RemoveAccount copyWith(
          void Function(AuthBlocEvent_RemoveAccount) updates) =>
      super.copyWith(
              (message) => updates(message as AuthBlocEvent_RemoveAccount))
          as AuthBlocEvent_RemoveAccount;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use AuthBlocEvent_RemoveAccount() / AuthBlocEvent_RemoveAccount.new instead')
  static AuthBlocEvent_RemoveAccount create() =>
      AuthBlocEvent_RemoveAccount._();
  static $pb.GeneratedMessage $_createMessage() =>
      AuthBlocEvent_RemoveAccount._();
  @$core.override
  AuthBlocEvent_RemoveAccount createEmptyInstance() =>
      AuthBlocEvent_RemoveAccount._();
  @$core.pragma('dart2js:noInline')
  static AuthBlocEvent_RemoveAccount getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AuthBlocEvent_RemoveAccount>(
          AuthBlocEvent_RemoveAccount.$_createMessage);
  static AuthBlocEvent_RemoveAccount? _defaultInstance;
}

class AuthBlocEvent_OtpRequest extends $pb.GeneratedMessage {
  factory AuthBlocEvent_OtpRequest({
    $core.String? email,
    $core.String? language,
    $core.bool? serviceAdmin,
  }) {
    final result = AuthBlocEvent_OtpRequest._();
    if (email != null) result.email = email;
    if (language != null) result.language = language;
    if (serviceAdmin != null) result.serviceAdmin = serviceAdmin;
    return result;
  }

  AuthBlocEvent_OtpRequest._();

  factory AuthBlocEvent_OtpRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AuthBlocEvent_OtpRequest()..mergeFromBuffer(data, registry);
  factory AuthBlocEvent_OtpRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AuthBlocEvent_OtpRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AuthBlocEvent.OtpRequest',
      createEmptyInstance: AuthBlocEvent_OtpRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'email')
    ..aOS(2, _omitFieldNames ? '' : 'language')
    ..aOB(3, _omitFieldNames ? '' : 'serviceAdmin', protoName: 'serviceAdmin')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AuthBlocEvent_OtpRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AuthBlocEvent_OtpRequest copyWith(
          void Function(AuthBlocEvent_OtpRequest) updates) =>
      super.copyWith((message) => updates(message as AuthBlocEvent_OtpRequest))
          as AuthBlocEvent_OtpRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use AuthBlocEvent_OtpRequest() / AuthBlocEvent_OtpRequest.new instead')
  static AuthBlocEvent_OtpRequest create() => AuthBlocEvent_OtpRequest._();
  static $pb.GeneratedMessage $_createMessage() => AuthBlocEvent_OtpRequest._();
  @$core.override
  AuthBlocEvent_OtpRequest createEmptyInstance() =>
      AuthBlocEvent_OtpRequest._();
  @$core.pragma('dart2js:noInline')
  static AuthBlocEvent_OtpRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AuthBlocEvent_OtpRequest>(
          AuthBlocEvent_OtpRequest.$_createMessage);
  static AuthBlocEvent_OtpRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get email => $_getSZ(0);
  @$pb.TagNumber(1)
  set email($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEmail() => $_has(0);
  @$pb.TagNumber(1)
  void clearEmail() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get language => $_getSZ(1);
  @$pb.TagNumber(2)
  set language($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLanguage() => $_has(1);
  @$pb.TagNumber(2)
  void clearLanguage() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get serviceAdmin => $_getBF(2);
  @$pb.TagNumber(3)
  set serviceAdmin($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasServiceAdmin() => $_has(2);
  @$pb.TagNumber(3)
  void clearServiceAdmin() => $_clearField(3);
}

class AuthBlocEvent_OtpVerify extends $pb.GeneratedMessage {
  factory AuthBlocEvent_OtpVerify({
    $core.String? email,
    $core.String? otpId,
    $core.String? code,
    $core.bool? serviceAdmin,
  }) {
    final result = AuthBlocEvent_OtpVerify._();
    if (email != null) result.email = email;
    if (otpId != null) result.otpId = otpId;
    if (code != null) result.code = code;
    if (serviceAdmin != null) result.serviceAdmin = serviceAdmin;
    return result;
  }

  AuthBlocEvent_OtpVerify._();

  factory AuthBlocEvent_OtpVerify.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AuthBlocEvent_OtpVerify()..mergeFromBuffer(data, registry);
  factory AuthBlocEvent_OtpVerify.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AuthBlocEvent_OtpVerify()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AuthBlocEvent.OtpVerify',
      createEmptyInstance: AuthBlocEvent_OtpVerify.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'email')
    ..aOS(2, _omitFieldNames ? '' : 'otpId', protoName: 'otpId')
    ..aOS(3, _omitFieldNames ? '' : 'code')
    ..aOB(4, _omitFieldNames ? '' : 'serviceAdmin', protoName: 'serviceAdmin')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AuthBlocEvent_OtpVerify clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AuthBlocEvent_OtpVerify copyWith(
          void Function(AuthBlocEvent_OtpVerify) updates) =>
      super.copyWith((message) => updates(message as AuthBlocEvent_OtpVerify))
          as AuthBlocEvent_OtpVerify;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use AuthBlocEvent_OtpVerify() / AuthBlocEvent_OtpVerify.new instead')
  static AuthBlocEvent_OtpVerify create() => AuthBlocEvent_OtpVerify._();
  static $pb.GeneratedMessage $_createMessage() => AuthBlocEvent_OtpVerify._();
  @$core.override
  AuthBlocEvent_OtpVerify createEmptyInstance() => AuthBlocEvent_OtpVerify._();
  @$core.pragma('dart2js:noInline')
  static AuthBlocEvent_OtpVerify getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AuthBlocEvent_OtpVerify>(
          AuthBlocEvent_OtpVerify.$_createMessage);
  static AuthBlocEvent_OtpVerify? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get email => $_getSZ(0);
  @$pb.TagNumber(1)
  set email($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEmail() => $_has(0);
  @$pb.TagNumber(1)
  void clearEmail() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get otpId => $_getSZ(1);
  @$pb.TagNumber(2)
  set otpId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasOtpId() => $_has(1);
  @$pb.TagNumber(2)
  void clearOtpId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get code => $_getSZ(2);
  @$pb.TagNumber(3)
  set code($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCode() => $_has(2);
  @$pb.TagNumber(3)
  void clearCode() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get serviceAdmin => $_getBF(3);
  @$pb.TagNumber(4)
  set serviceAdmin($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasServiceAdmin() => $_has(3);
  @$pb.TagNumber(4)
  void clearServiceAdmin() => $_clearField(4);
}

class AuthBlocEvent_OtpCancel extends $pb.GeneratedMessage {
  factory AuthBlocEvent_OtpCancel() => AuthBlocEvent_OtpCancel._();

  AuthBlocEvent_OtpCancel._();

  factory AuthBlocEvent_OtpCancel.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AuthBlocEvent_OtpCancel()..mergeFromBuffer(data, registry);
  factory AuthBlocEvent_OtpCancel.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AuthBlocEvent_OtpCancel()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AuthBlocEvent.OtpCancel',
      createEmptyInstance: AuthBlocEvent_OtpCancel.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AuthBlocEvent_OtpCancel clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AuthBlocEvent_OtpCancel copyWith(
          void Function(AuthBlocEvent_OtpCancel) updates) =>
      super.copyWith((message) => updates(message as AuthBlocEvent_OtpCancel))
          as AuthBlocEvent_OtpCancel;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use AuthBlocEvent_OtpCancel() / AuthBlocEvent_OtpCancel.new instead')
  static AuthBlocEvent_OtpCancel create() => AuthBlocEvent_OtpCancel._();
  static $pb.GeneratedMessage $_createMessage() => AuthBlocEvent_OtpCancel._();
  @$core.override
  AuthBlocEvent_OtpCancel createEmptyInstance() => AuthBlocEvent_OtpCancel._();
  @$core.pragma('dart2js:noInline')
  static AuthBlocEvent_OtpCancel getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AuthBlocEvent_OtpCancel>(
          AuthBlocEvent_OtpCancel.$_createMessage);
  static AuthBlocEvent_OtpCancel? _defaultInstance;
}

enum AuthBlocEvent_EventType {
  emailLogin,
  emailSignup,
  emailForgotPassword,
  logout,
  startup,
  removeAccount,
  otpRequest,
  otpVerify,
  otpCancel,
  notSet
}

class AuthBlocEvent extends $pb.GeneratedMessage {
  factory AuthBlocEvent({
    AuthBlocEvent_EmailLogin? emailLogin,
    AuthBlocEvent_EmailSignup? emailSignup,
    AuthBlocEvent_EmailForgotPassword? emailForgotPassword,
    AuthBlocEvent_Logout? logout,
    AuthBlocEvent_AppStartup? startup,
    AuthBlocEvent_RemoveAccount? removeAccount,
    AuthBlocEvent_OtpRequest? otpRequest,
    AuthBlocEvent_OtpVerify? otpVerify,
    AuthBlocEvent_OtpCancel? otpCancel,
  }) {
    final result = AuthBlocEvent._();
    if (emailLogin != null) result.emailLogin = emailLogin;
    if (emailSignup != null) result.emailSignup = emailSignup;
    if (emailForgotPassword != null)
      result.emailForgotPassword = emailForgotPassword;
    if (logout != null) result.logout = logout;
    if (startup != null) result.startup = startup;
    if (removeAccount != null) result.removeAccount = removeAccount;
    if (otpRequest != null) result.otpRequest = otpRequest;
    if (otpVerify != null) result.otpVerify = otpVerify;
    if (otpCancel != null) result.otpCancel = otpCancel;
    return result;
  }

  AuthBlocEvent._();

  factory AuthBlocEvent.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AuthBlocEvent()..mergeFromBuffer(data, registry);
  factory AuthBlocEvent.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AuthBlocEvent()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, AuthBlocEvent_EventType>
      _AuthBlocEvent_EventTypeByTag = {
    1: AuthBlocEvent_EventType.emailLogin,
    2: AuthBlocEvent_EventType.emailSignup,
    3: AuthBlocEvent_EventType.emailForgotPassword,
    4: AuthBlocEvent_EventType.logout,
    5: AuthBlocEvent_EventType.startup,
    6: AuthBlocEvent_EventType.removeAccount,
    7: AuthBlocEvent_EventType.otpRequest,
    8: AuthBlocEvent_EventType.otpVerify,
    9: AuthBlocEvent_EventType.otpCancel,
    0: AuthBlocEvent_EventType.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AuthBlocEvent',
      createEmptyInstance: AuthBlocEvent.$_createMessage)
    ..oo(0, [1, 2, 3, 4, 5, 6, 7, 8, 9])
    ..aOM<AuthBlocEvent_EmailLogin>(1, _omitFieldNames ? '' : 'emailLogin',
        protoName: 'emailLogin',
        subBuilder: AuthBlocEvent_EmailLogin.$_createMessage)
    ..aOM<AuthBlocEvent_EmailSignup>(2, _omitFieldNames ? '' : 'emailSignup',
        protoName: 'emailSignup',
        subBuilder: AuthBlocEvent_EmailSignup.$_createMessage)
    ..aOM<AuthBlocEvent_EmailForgotPassword>(
        3, _omitFieldNames ? '' : 'emailForgotPassword',
        protoName: 'emailForgotPassword',
        subBuilder: AuthBlocEvent_EmailForgotPassword.$_createMessage)
    ..aOM<AuthBlocEvent_Logout>(4, _omitFieldNames ? '' : 'logout',
        subBuilder: AuthBlocEvent_Logout.$_createMessage)
    ..aOM<AuthBlocEvent_AppStartup>(5, _omitFieldNames ? '' : 'startup',
        subBuilder: AuthBlocEvent_AppStartup.$_createMessage)
    ..aOM<AuthBlocEvent_RemoveAccount>(
        6, _omitFieldNames ? '' : 'removeAccount',
        protoName: 'removeAccount',
        subBuilder: AuthBlocEvent_RemoveAccount.$_createMessage)
    ..aOM<AuthBlocEvent_OtpRequest>(7, _omitFieldNames ? '' : 'otpRequest',
        protoName: 'otpRequest',
        subBuilder: AuthBlocEvent_OtpRequest.$_createMessage)
    ..aOM<AuthBlocEvent_OtpVerify>(8, _omitFieldNames ? '' : 'otpVerify',
        protoName: 'otpVerify',
        subBuilder: AuthBlocEvent_OtpVerify.$_createMessage)
    ..aOM<AuthBlocEvent_OtpCancel>(9, _omitFieldNames ? '' : 'otpCancel',
        protoName: 'otpCancel',
        subBuilder: AuthBlocEvent_OtpCancel.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AuthBlocEvent clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AuthBlocEvent copyWith(void Function(AuthBlocEvent) updates) =>
      super.copyWith((message) => updates(message as AuthBlocEvent))
          as AuthBlocEvent;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use AuthBlocEvent() / AuthBlocEvent.new instead')
  static AuthBlocEvent create() => AuthBlocEvent._();
  static $pb.GeneratedMessage $_createMessage() => AuthBlocEvent._();
  @$core.override
  AuthBlocEvent createEmptyInstance() => AuthBlocEvent._();
  @$core.pragma('dart2js:noInline')
  static AuthBlocEvent getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<AuthBlocEvent>(
          AuthBlocEvent.$_createMessage);
  static AuthBlocEvent? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  @$pb.TagNumber(3)
  @$pb.TagNumber(4)
  @$pb.TagNumber(5)
  @$pb.TagNumber(6)
  @$pb.TagNumber(7)
  @$pb.TagNumber(8)
  @$pb.TagNumber(9)
  AuthBlocEvent_EventType whichEventType() =>
      _AuthBlocEvent_EventTypeByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  @$pb.TagNumber(3)
  @$pb.TagNumber(4)
  @$pb.TagNumber(5)
  @$pb.TagNumber(6)
  @$pb.TagNumber(7)
  @$pb.TagNumber(8)
  @$pb.TagNumber(9)
  void clearEventType() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  AuthBlocEvent_EmailLogin get emailLogin => $_getN(0);
  @$pb.TagNumber(1)
  set emailLogin(AuthBlocEvent_EmailLogin value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasEmailLogin() => $_has(0);
  @$pb.TagNumber(1)
  void clearEmailLogin() => $_clearField(1);
  @$pb.TagNumber(1)
  AuthBlocEvent_EmailLogin ensureEmailLogin() => $_ensure(0);

  @$pb.TagNumber(2)
  AuthBlocEvent_EmailSignup get emailSignup => $_getN(1);
  @$pb.TagNumber(2)
  set emailSignup(AuthBlocEvent_EmailSignup value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasEmailSignup() => $_has(1);
  @$pb.TagNumber(2)
  void clearEmailSignup() => $_clearField(2);
  @$pb.TagNumber(2)
  AuthBlocEvent_EmailSignup ensureEmailSignup() => $_ensure(1);

  @$pb.TagNumber(3)
  AuthBlocEvent_EmailForgotPassword get emailForgotPassword => $_getN(2);
  @$pb.TagNumber(3)
  set emailForgotPassword(AuthBlocEvent_EmailForgotPassword value) =>
      $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasEmailForgotPassword() => $_has(2);
  @$pb.TagNumber(3)
  void clearEmailForgotPassword() => $_clearField(3);
  @$pb.TagNumber(3)
  AuthBlocEvent_EmailForgotPassword ensureEmailForgotPassword() => $_ensure(2);

  @$pb.TagNumber(4)
  AuthBlocEvent_Logout get logout => $_getN(3);
  @$pb.TagNumber(4)
  set logout(AuthBlocEvent_Logout value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasLogout() => $_has(3);
  @$pb.TagNumber(4)
  void clearLogout() => $_clearField(4);
  @$pb.TagNumber(4)
  AuthBlocEvent_Logout ensureLogout() => $_ensure(3);

  @$pb.TagNumber(5)
  AuthBlocEvent_AppStartup get startup => $_getN(4);
  @$pb.TagNumber(5)
  set startup(AuthBlocEvent_AppStartup value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasStartup() => $_has(4);
  @$pb.TagNumber(5)
  void clearStartup() => $_clearField(5);
  @$pb.TagNumber(5)
  AuthBlocEvent_AppStartup ensureStartup() => $_ensure(4);

  @$pb.TagNumber(6)
  AuthBlocEvent_RemoveAccount get removeAccount => $_getN(5);
  @$pb.TagNumber(6)
  set removeAccount(AuthBlocEvent_RemoveAccount value) => $_setField(6, value);
  @$pb.TagNumber(6)
  $core.bool hasRemoveAccount() => $_has(5);
  @$pb.TagNumber(6)
  void clearRemoveAccount() => $_clearField(6);
  @$pb.TagNumber(6)
  AuthBlocEvent_RemoveAccount ensureRemoveAccount() => $_ensure(5);

  @$pb.TagNumber(7)
  AuthBlocEvent_OtpRequest get otpRequest => $_getN(6);
  @$pb.TagNumber(7)
  set otpRequest(AuthBlocEvent_OtpRequest value) => $_setField(7, value);
  @$pb.TagNumber(7)
  $core.bool hasOtpRequest() => $_has(6);
  @$pb.TagNumber(7)
  void clearOtpRequest() => $_clearField(7);
  @$pb.TagNumber(7)
  AuthBlocEvent_OtpRequest ensureOtpRequest() => $_ensure(6);

  @$pb.TagNumber(8)
  AuthBlocEvent_OtpVerify get otpVerify => $_getN(7);
  @$pb.TagNumber(8)
  set otpVerify(AuthBlocEvent_OtpVerify value) => $_setField(8, value);
  @$pb.TagNumber(8)
  $core.bool hasOtpVerify() => $_has(7);
  @$pb.TagNumber(8)
  void clearOtpVerify() => $_clearField(8);
  @$pb.TagNumber(8)
  AuthBlocEvent_OtpVerify ensureOtpVerify() => $_ensure(7);

  @$pb.TagNumber(9)
  AuthBlocEvent_OtpCancel get otpCancel => $_getN(8);
  @$pb.TagNumber(9)
  set otpCancel(AuthBlocEvent_OtpCancel value) => $_setField(9, value);
  @$pb.TagNumber(9)
  $core.bool hasOtpCancel() => $_has(8);
  @$pb.TagNumber(9)
  void clearOtpCancel() => $_clearField(9);
  @$pb.TagNumber(9)
  AuthBlocEvent_OtpCancel ensureOtpCancel() => $_ensure(8);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
