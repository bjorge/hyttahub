// This is a generated file - do not edit.
//
// Generated from app_events.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:protobuf/protobuf.dart' as $pb;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class AppEvent_Move extends $pb.GeneratedMessage {
  factory AppEvent_Move({
    $core.int? x,
    $core.int? y,
    $core.int? player,
  }) {
    final result = AppEvent_Move._();
    if (x != null) result.x = x;
    if (y != null) result.y = y;
    if (player != null) result.player = player;
    return result;
  }

  AppEvent_Move._();

  factory AppEvent_Move.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppEvent_Move()..mergeFromBuffer(data, registry);
  factory AppEvent_Move.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppEvent_Move()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AppEvent.Move',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'hyttahub.example.tictactoe'),
      createEmptyInstance: AppEvent_Move.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'x')
    ..aI(2, _omitFieldNames ? '' : 'y')
    ..aI(3, _omitFieldNames ? '' : 'player')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppEvent_Move clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppEvent_Move copyWith(void Function(AppEvent_Move) updates) =>
      super.copyWith((message) => updates(message as AppEvent_Move))
          as AppEvent_Move;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use AppEvent_Move() / AppEvent_Move.new instead')
  static AppEvent_Move create() => AppEvent_Move._();
  static $pb.GeneratedMessage $_createMessage() => AppEvent_Move._();
  @$core.override
  AppEvent_Move createEmptyInstance() => AppEvent_Move._();
  @$core.pragma('dart2js:noInline')
  static AppEvent_Move getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<AppEvent_Move>(
          AppEvent_Move.$_createMessage);
  static AppEvent_Move? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get x => $_getIZ(0);
  @$pb.TagNumber(1)
  set x($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasX() => $_has(0);
  @$pb.TagNumber(1)
  void clearX() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get y => $_getIZ(1);
  @$pb.TagNumber(2)
  set y($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasY() => $_has(1);
  @$pb.TagNumber(2)
  void clearY() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get player => $_getIZ(2);
  @$pb.TagNumber(3)
  set player($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPlayer() => $_has(2);
  @$pb.TagNumber(3)
  void clearPlayer() => $_clearField(3);
}

class AppEvent_StartGame extends $pb.GeneratedMessage {
  factory AppEvent_StartGame({
    $core.bool? vsBot,
  }) {
    final result = AppEvent_StartGame._();
    if (vsBot != null) result.vsBot = vsBot;
    return result;
  }

  AppEvent_StartGame._();

  factory AppEvent_StartGame.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppEvent_StartGame()..mergeFromBuffer(data, registry);
  factory AppEvent_StartGame.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppEvent_StartGame()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AppEvent.StartGame',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'hyttahub.example.tictactoe'),
      createEmptyInstance: AppEvent_StartGame.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'vsBot')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppEvent_StartGame clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppEvent_StartGame copyWith(void Function(AppEvent_StartGame) updates) =>
      super.copyWith((message) => updates(message as AppEvent_StartGame))
          as AppEvent_StartGame;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use AppEvent_StartGame() / AppEvent_StartGame.new instead')
  static AppEvent_StartGame create() => AppEvent_StartGame._();
  static $pb.GeneratedMessage $_createMessage() => AppEvent_StartGame._();
  @$core.override
  AppEvent_StartGame createEmptyInstance() => AppEvent_StartGame._();
  @$core.pragma('dart2js:noInline')
  static AppEvent_StartGame getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AppEvent_StartGame>(
          AppEvent_StartGame.$_createMessage);
  static AppEvent_StartGame? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get vsBot => $_getBF(0);
  @$pb.TagNumber(1)
  set vsBot($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVsBot() => $_has(0);
  @$pb.TagNumber(1)
  void clearVsBot() => $_clearField(1);
}

class AppEvent_PlayAgain extends $pb.GeneratedMessage {
  factory AppEvent_PlayAgain() => AppEvent_PlayAgain._();

  AppEvent_PlayAgain._();

  factory AppEvent_PlayAgain.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppEvent_PlayAgain()..mergeFromBuffer(data, registry);
  factory AppEvent_PlayAgain.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppEvent_PlayAgain()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AppEvent.PlayAgain',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'hyttahub.example.tictactoe'),
      createEmptyInstance: AppEvent_PlayAgain.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppEvent_PlayAgain clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppEvent_PlayAgain copyWith(void Function(AppEvent_PlayAgain) updates) =>
      super.copyWith((message) => updates(message as AppEvent_PlayAgain))
          as AppEvent_PlayAgain;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use AppEvent_PlayAgain() / AppEvent_PlayAgain.new instead')
  static AppEvent_PlayAgain create() => AppEvent_PlayAgain._();
  static $pb.GeneratedMessage $_createMessage() => AppEvent_PlayAgain._();
  @$core.override
  AppEvent_PlayAgain createEmptyInstance() => AppEvent_PlayAgain._();
  @$core.pragma('dart2js:noInline')
  static AppEvent_PlayAgain getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AppEvent_PlayAgain>(
          AppEvent_PlayAgain.$_createMessage);
  static AppEvent_PlayAgain? _defaultInstance;
}

/// The waiting player claims the win after the opponent's turn timer ran
/// out. Only the player who is not on turn may claim.
class AppEvent_ClaimTimeoutWin extends $pb.GeneratedMessage {
  factory AppEvent_ClaimTimeoutWin({
    $fixnum.Int64? waitedMs,
  }) {
    final result = AppEvent_ClaimTimeoutWin._();
    if (waitedMs != null) result.waitedMs = waitedMs;
    return result;
  }

  AppEvent_ClaimTimeoutWin._();

  factory AppEvent_ClaimTimeoutWin.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppEvent_ClaimTimeoutWin()..mergeFromBuffer(data, registry);
  factory AppEvent_ClaimTimeoutWin.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppEvent_ClaimTimeoutWin()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AppEvent.ClaimTimeoutWin',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'hyttahub.example.tictactoe'),
      createEmptyInstance: AppEvent_ClaimTimeoutWin.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'waitedMs')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppEvent_ClaimTimeoutWin clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppEvent_ClaimTimeoutWin copyWith(
          void Function(AppEvent_ClaimTimeoutWin) updates) =>
      super.copyWith((message) => updates(message as AppEvent_ClaimTimeoutWin))
          as AppEvent_ClaimTimeoutWin;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use AppEvent_ClaimTimeoutWin() / AppEvent_ClaimTimeoutWin.new instead')
  static AppEvent_ClaimTimeoutWin create() => AppEvent_ClaimTimeoutWin._();
  static $pb.GeneratedMessage $_createMessage() => AppEvent_ClaimTimeoutWin._();
  @$core.override
  AppEvent_ClaimTimeoutWin createEmptyInstance() =>
      AppEvent_ClaimTimeoutWin._();
  @$core.pragma('dart2js:noInline')
  static AppEvent_ClaimTimeoutWin getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AppEvent_ClaimTimeoutWin>(
          AppEvent_ClaimTimeoutWin.$_createMessage);
  static AppEvent_ClaimTimeoutWin? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get waitedMs => $_getI64(0);
  @$pb.TagNumber(1)
  set waitedMs($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasWaitedMs() => $_has(0);
  @$pb.TagNumber(1)
  void clearWaitedMs() => $_clearField(1);
}

enum AppEvent_Event { move, startGame, playAgain, claimTimeoutWin, notSet }

class AppEvent extends $pb.GeneratedMessage {
  factory AppEvent({
    AppEvent_Move? move,
    AppEvent_StartGame? startGame,
    AppEvent_PlayAgain? playAgain,
    AppEvent_ClaimTimeoutWin? claimTimeoutWin,
  }) {
    final result = AppEvent._();
    if (move != null) result.move = move;
    if (startGame != null) result.startGame = startGame;
    if (playAgain != null) result.playAgain = playAgain;
    if (claimTimeoutWin != null) result.claimTimeoutWin = claimTimeoutWin;
    return result;
  }

  AppEvent._();

  factory AppEvent.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppEvent()..mergeFromBuffer(data, registry);
  factory AppEvent.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppEvent()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, AppEvent_Event> _AppEvent_EventByTag = {
    1: AppEvent_Event.move,
    2: AppEvent_Event.startGame,
    3: AppEvent_Event.playAgain,
    4: AppEvent_Event.claimTimeoutWin,
    0: AppEvent_Event.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AppEvent',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'hyttahub.example.tictactoe'),
      createEmptyInstance: AppEvent.$_createMessage)
    ..oo(0, [1, 2, 3, 4])
    ..aOM<AppEvent_Move>(1, _omitFieldNames ? '' : 'move',
        subBuilder: AppEvent_Move.$_createMessage)
    ..aOM<AppEvent_StartGame>(2, _omitFieldNames ? '' : 'startGame',
        protoName: 'startGame', subBuilder: AppEvent_StartGame.$_createMessage)
    ..aOM<AppEvent_PlayAgain>(3, _omitFieldNames ? '' : 'playAgain',
        protoName: 'playAgain', subBuilder: AppEvent_PlayAgain.$_createMessage)
    ..aOM<AppEvent_ClaimTimeoutWin>(4, _omitFieldNames ? '' : 'claimTimeoutWin',
        protoName: 'claimTimeoutWin',
        subBuilder: AppEvent_ClaimTimeoutWin.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppEvent clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppEvent copyWith(void Function(AppEvent) updates) =>
      super.copyWith((message) => updates(message as AppEvent)) as AppEvent;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use AppEvent() / AppEvent.new instead')
  static AppEvent create() => AppEvent._();
  static $pb.GeneratedMessage $_createMessage() => AppEvent._();
  @$core.override
  AppEvent createEmptyInstance() => AppEvent._();
  @$core.pragma('dart2js:noInline')
  static AppEvent getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AppEvent>(AppEvent.$_createMessage);
  static AppEvent? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  @$pb.TagNumber(3)
  @$pb.TagNumber(4)
  AppEvent_Event whichEvent() => _AppEvent_EventByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  @$pb.TagNumber(3)
  @$pb.TagNumber(4)
  void clearEvent() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  AppEvent_Move get move => $_getN(0);
  @$pb.TagNumber(1)
  set move(AppEvent_Move value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasMove() => $_has(0);
  @$pb.TagNumber(1)
  void clearMove() => $_clearField(1);
  @$pb.TagNumber(1)
  AppEvent_Move ensureMove() => $_ensure(0);

  @$pb.TagNumber(2)
  AppEvent_StartGame get startGame => $_getN(1);
  @$pb.TagNumber(2)
  set startGame(AppEvent_StartGame value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasStartGame() => $_has(1);
  @$pb.TagNumber(2)
  void clearStartGame() => $_clearField(2);
  @$pb.TagNumber(2)
  AppEvent_StartGame ensureStartGame() => $_ensure(1);

  @$pb.TagNumber(3)
  AppEvent_PlayAgain get playAgain => $_getN(2);
  @$pb.TagNumber(3)
  set playAgain(AppEvent_PlayAgain value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasPlayAgain() => $_has(2);
  @$pb.TagNumber(3)
  void clearPlayAgain() => $_clearField(3);
  @$pb.TagNumber(3)
  AppEvent_PlayAgain ensurePlayAgain() => $_ensure(2);

  @$pb.TagNumber(4)
  AppEvent_ClaimTimeoutWin get claimTimeoutWin => $_getN(3);
  @$pb.TagNumber(4)
  set claimTimeoutWin(AppEvent_ClaimTimeoutWin value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasClaimTimeoutWin() => $_has(3);
  @$pb.TagNumber(4)
  void clearClaimTimeoutWin() => $_clearField(4);
  @$pb.TagNumber(4)
  AppEvent_ClaimTimeoutWin ensureClaimTimeoutWin() => $_ensure(3);
}

/// the final site event will contain this app event
class SubmitAppEvent_SiteEvent extends $pb.GeneratedMessage {
  factory SubmitAppEvent_SiteEvent({
    $core.int? version,
    $core.int? author,
  }) {
    final result = SubmitAppEvent_SiteEvent._();
    if (version != null) result.version = version;
    if (author != null) result.author = author;
    return result;
  }

  SubmitAppEvent_SiteEvent._();

  factory SubmitAppEvent_SiteEvent.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SubmitAppEvent_SiteEvent()..mergeFromBuffer(data, registry);
  factory SubmitAppEvent_SiteEvent.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SubmitAppEvent_SiteEvent()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SubmitAppEvent.SiteEvent',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'hyttahub.example.tictactoe'),
      createEmptyInstance: SubmitAppEvent_SiteEvent.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'version')
    ..aI(2, _omitFieldNames ? '' : 'author')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SubmitAppEvent_SiteEvent clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SubmitAppEvent_SiteEvent copyWith(
          void Function(SubmitAppEvent_SiteEvent) updates) =>
      super.copyWith((message) => updates(message as SubmitAppEvent_SiteEvent))
          as SubmitAppEvent_SiteEvent;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SubmitAppEvent_SiteEvent() / SubmitAppEvent_SiteEvent.new instead')
  static SubmitAppEvent_SiteEvent create() => SubmitAppEvent_SiteEvent._();
  static $pb.GeneratedMessage $_createMessage() => SubmitAppEvent_SiteEvent._();
  @$core.override
  SubmitAppEvent_SiteEvent createEmptyInstance() =>
      SubmitAppEvent_SiteEvent._();
  @$core.pragma('dart2js:noInline')
  static SubmitAppEvent_SiteEvent getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SubmitAppEvent_SiteEvent>(
          SubmitAppEvent_SiteEvent.$_createMessage);
  static SubmitAppEvent_SiteEvent? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get version => $_getIZ(0);
  @$pb.TagNumber(1)
  set version($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVersion() => $_has(0);
  @$pb.TagNumber(1)
  void clearVersion() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get author => $_getIZ(1);
  @$pb.TagNumber(2)
  set author($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAuthor() => $_has(1);
  @$pb.TagNumber(2)
  void clearAuthor() => $_clearField(2);
}

/// The SubmitAppEvent is passed to the submit bloc handler
/// PII (ex. email) is allowed in this message since not stored to immutable
/// records
class SubmitAppEvent extends $pb.GeneratedMessage {
  factory SubmitAppEvent({
    AppEvent? appEvent,
    SubmitAppEvent_SiteEvent? siteEvent,
    $core.String? authorEmail,
  }) {
    final result = SubmitAppEvent._();
    if (appEvent != null) result.appEvent = appEvent;
    if (siteEvent != null) result.siteEvent = siteEvent;
    if (authorEmail != null) result.authorEmail = authorEmail;
    return result;
  }

  SubmitAppEvent._();

  factory SubmitAppEvent.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SubmitAppEvent()..mergeFromBuffer(data, registry);
  factory SubmitAppEvent.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SubmitAppEvent()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SubmitAppEvent',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'hyttahub.example.tictactoe'),
      createEmptyInstance: SubmitAppEvent.$_createMessage)
    ..aOM<AppEvent>(1, _omitFieldNames ? '' : 'appEvent',
        protoName: 'appEvent', subBuilder: AppEvent.$_createMessage)
    ..aOM<SubmitAppEvent_SiteEvent>(2, _omitFieldNames ? '' : 'siteEvent',
        protoName: 'siteEvent',
        subBuilder: SubmitAppEvent_SiteEvent.$_createMessage)
    ..aOS(3, _omitFieldNames ? '' : 'authorEmail', protoName: 'authorEmail')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SubmitAppEvent clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SubmitAppEvent copyWith(void Function(SubmitAppEvent) updates) =>
      super.copyWith((message) => updates(message as SubmitAppEvent))
          as SubmitAppEvent;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SubmitAppEvent() / SubmitAppEvent.new instead')
  static SubmitAppEvent create() => SubmitAppEvent._();
  static $pb.GeneratedMessage $_createMessage() => SubmitAppEvent._();
  @$core.override
  SubmitAppEvent createEmptyInstance() => SubmitAppEvent._();
  @$core.pragma('dart2js:noInline')
  static SubmitAppEvent getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SubmitAppEvent>(
          SubmitAppEvent.$_createMessage);
  static SubmitAppEvent? _defaultInstance;

  @$pb.TagNumber(1)
  AppEvent get appEvent => $_getN(0);
  @$pb.TagNumber(1)
  set appEvent(AppEvent value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasAppEvent() => $_has(0);
  @$pb.TagNumber(1)
  void clearAppEvent() => $_clearField(1);
  @$pb.TagNumber(1)
  AppEvent ensureAppEvent() => $_ensure(0);

  @$pb.TagNumber(2)
  SubmitAppEvent_SiteEvent get siteEvent => $_getN(1);
  @$pb.TagNumber(2)
  set siteEvent(SubmitAppEvent_SiteEvent value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasSiteEvent() => $_has(1);
  @$pb.TagNumber(2)
  void clearSiteEvent() => $_clearField(2);
  @$pb.TagNumber(2)
  SubmitAppEvent_SiteEvent ensureSiteEvent() => $_ensure(1);

  @$pb.TagNumber(3)
  $core.String get authorEmail => $_getSZ(2);
  @$pb.TagNumber(3)
  set authorEmail($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasAuthorEmail() => $_has(2);
  @$pb.TagNumber(3)
  void clearAuthorEmail() => $_clearField(3);
}

/// The AppEventRecord is a representation of the actual record stored in the
/// database This record is used just for display purposes in the client
class AppEventRecord extends $pb.GeneratedMessage {
  factory AppEventRecord({
    $core.String? isoDate,
    $core.int? version,
    AppEvent? appEvent,
  }) {
    final result = AppEventRecord._();
    if (isoDate != null) result.isoDate = isoDate;
    if (version != null) result.version = version;
    if (appEvent != null) result.appEvent = appEvent;
    return result;
  }

  AppEventRecord._();

  factory AppEventRecord.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppEventRecord()..mergeFromBuffer(data, registry);
  factory AppEventRecord.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppEventRecord()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AppEventRecord',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'hyttahub.example.tictactoe'),
      createEmptyInstance: AppEventRecord.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'isoDate', protoName: 'isoDate')
    ..aI(2, _omitFieldNames ? '' : 'version')
    ..aOM<AppEvent>(3, _omitFieldNames ? '' : 'appEvent',
        protoName: 'appEvent', subBuilder: AppEvent.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppEventRecord clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppEventRecord copyWith(void Function(AppEventRecord) updates) =>
      super.copyWith((message) => updates(message as AppEventRecord))
          as AppEventRecord;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use AppEventRecord() / AppEventRecord.new instead')
  static AppEventRecord create() => AppEventRecord._();
  static $pb.GeneratedMessage $_createMessage() => AppEventRecord._();
  @$core.override
  AppEventRecord createEmptyInstance() => AppEventRecord._();
  @$core.pragma('dart2js:noInline')
  static AppEventRecord getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<AppEventRecord>(
          AppEventRecord.$_createMessage);
  static AppEventRecord? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get isoDate => $_getSZ(0);
  @$pb.TagNumber(1)
  set isoDate($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasIsoDate() => $_has(0);
  @$pb.TagNumber(1)
  void clearIsoDate() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get version => $_getIZ(1);
  @$pb.TagNumber(2)
  set version($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasVersion() => $_has(1);
  @$pb.TagNumber(2)
  void clearVersion() => $_clearField(2);

  @$pb.TagNumber(3)
  AppEvent get appEvent => $_getN(2);
  @$pb.TagNumber(3)
  set appEvent(AppEvent value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasAppEvent() => $_has(2);
  @$pb.TagNumber(3)
  void clearAppEvent() => $_clearField(3);
  @$pb.TagNumber(3)
  AppEvent ensureAppEvent() => $_ensure(2);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
