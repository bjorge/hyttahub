// This is a generated file - do not edit.
//
// Generated from optimistic_test.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'package:hyttahub/proto/optimistic_replay.pb.dart' as $0;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

/// The game: a string that moves append to.
class TestGame extends $pb.GeneratedMessage {
  factory TestGame({
    $core.String? text,
    $core.int? moves,
  }) {
    final result = TestGame._();
    if (text != null) result.text = text;
    if (moves != null) result.moves = moves;
    return result;
  }

  TestGame._();

  factory TestGame.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TestGame()..mergeFromBuffer(data, registry);
  factory TestGame.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TestGame()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TestGame',
      createEmptyInstance: TestGame.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'text')
    ..aI(2, _omitFieldNames ? '' : 'moves')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TestGame clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TestGame copyWith(void Function(TestGame) updates) =>
      super.copyWith((message) => updates(message as TestGame)) as TestGame;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TestGame() / TestGame.new instead')
  static TestGame create() => TestGame._();
  static $pb.GeneratedMessage $_createMessage() => TestGame._();
  @$core.override
  TestGame createEmptyInstance() => TestGame._();
  @$core.pragma('dart2js:noInline')
  static TestGame getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<TestGame>(TestGame.$_createMessage);
  static TestGame? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get text => $_getSZ(0);
  @$pb.TagNumber(1)
  set text($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasText() => $_has(0);
  @$pb.TagNumber(1)
  void clearText() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get moves => $_getIZ(1);
  @$pb.TagNumber(2)
  set moves($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMoves() => $_has(1);
  @$pb.TagNumber(2)
  void clearMoves() => $_clearField(2);
}

class TestGameEvent extends $pb.GeneratedMessage {
  factory TestGameEvent({
    $core.String? append,
    $core.bool? awaitEchoPolicy,
    $core.bool? reject,
  }) {
    final result = TestGameEvent._();
    if (append != null) result.append = append;
    if (awaitEchoPolicy != null) result.awaitEchoPolicy = awaitEchoPolicy;
    if (reject != null) result.reject = reject;
    return result;
  }

  TestGameEvent._();

  factory TestGameEvent.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TestGameEvent()..mergeFromBuffer(data, registry);
  factory TestGameEvent.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TestGameEvent()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TestGameEvent',
      createEmptyInstance: TestGameEvent.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'append')
    ..aOB(2, _omitFieldNames ? '' : 'awaitEchoPolicy')
    ..aOB(3, _omitFieldNames ? '' : 'reject')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TestGameEvent clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TestGameEvent copyWith(void Function(TestGameEvent) updates) =>
      super.copyWith((message) => updates(message as TestGameEvent))
          as TestGameEvent;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TestGameEvent() / TestGameEvent.new instead')
  static TestGameEvent create() => TestGameEvent._();
  static $pb.GeneratedMessage $_createMessage() => TestGameEvent._();
  @$core.override
  TestGameEvent createEmptyInstance() => TestGameEvent._();
  @$core.pragma('dart2js:noInline')
  static TestGameEvent getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<TestGameEvent>(
          TestGameEvent.$_createMessage);
  static TestGameEvent? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get append => $_getSZ(0);
  @$pb.TagNumber(1)
  set append($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAppend() => $_has(0);
  @$pb.TagNumber(1)
  void clearAppend() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get awaitEchoPolicy => $_getBF(1);
  @$pb.TagNumber(2)
  set awaitEchoPolicy($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAwaitEchoPolicy() => $_has(1);
  @$pb.TagNumber(2)
  void clearAwaitEchoPolicy() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get reject => $_getBF(2);
  @$pb.TagNumber(3)
  set reject($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasReject() => $_has(2);
  @$pb.TagNumber(3)
  void clearReject() => $_clearField(3);
}

/// Stand-in for an app's replay state.
class TestReplayState extends $pb.GeneratedMessage {
  factory TestReplayState({
    $core.Iterable<$core.MapEntry<$core.int, $core.String>>? events,
    TestGame? game,
    $core.String? gameType,
  }) {
    final result = TestReplayState._();
    if (events != null) result.events.addEntries(events);
    if (game != null) result.game = game;
    if (gameType != null) result.gameType = gameType;
    return result;
  }

  TestReplayState._();

  factory TestReplayState.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TestReplayState()..mergeFromBuffer(data, registry);
  factory TestReplayState.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TestReplayState()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TestReplayState',
      createEmptyInstance: TestReplayState.$_createMessage)
    ..m<$core.int, $core.String>(1, _omitFieldNames ? '' : 'events',
        entryClassName: 'TestReplayState.EventsEntry',
        keyFieldType: $pb.PbFieldType.O3,
        valueFieldType: $pb.PbFieldType.OS)
    ..aOM<TestGame>(2, _omitFieldNames ? '' : 'game',
        subBuilder: TestGame.$_createMessage)
    ..aOS(3, _omitFieldNames ? '' : 'gameType')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TestReplayState clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TestReplayState copyWith(void Function(TestReplayState) updates) =>
      super.copyWith((message) => updates(message as TestReplayState))
          as TestReplayState;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TestReplayState() / TestReplayState.new instead')
  static TestReplayState create() => TestReplayState._();
  static $pb.GeneratedMessage $_createMessage() => TestReplayState._();
  @$core.override
  TestReplayState createEmptyInstance() => TestReplayState._();
  @$core.pragma('dart2js:noInline')
  static TestReplayState getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<TestReplayState>(
          TestReplayState.$_createMessage);
  static TestReplayState? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbMap<$core.int, $core.String> get events => $_getMap(0);

  @$pb.TagNumber(2)
  TestGame get game => $_getN(1);
  @$pb.TagNumber(2)
  set game(TestGame value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasGame() => $_has(1);
  @$pb.TagNumber(2)
  void clearGame() => $_clearField(2);
  @$pb.TagNumber(2)
  TestGame ensureGame() => $_ensure(1);

  @$pb.TagNumber(3)
  $core.String get gameType => $_getSZ(2);
  @$pb.TagNumber(3)
  set gameType($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasGameType() => $_has(2);
  @$pb.TagNumber(3)
  void clearGameType() => $_clearField(3);
}

/// Stand-in for an app's optimistic state.
class TestOptimisticState extends $pb.GeneratedMessage {
  factory TestOptimisticState({
    $0.OptimisticSubmissionMeta? meta,
    TestGame? effective,
  }) {
    final result = TestOptimisticState._();
    if (meta != null) result.meta = meta;
    if (effective != null) result.effective = effective;
    return result;
  }

  TestOptimisticState._();

  factory TestOptimisticState.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TestOptimisticState()..mergeFromBuffer(data, registry);
  factory TestOptimisticState.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TestOptimisticState()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TestOptimisticState',
      createEmptyInstance: TestOptimisticState.$_createMessage)
    ..aOM<$0.OptimisticSubmissionMeta>(1, _omitFieldNames ? '' : 'meta',
        subBuilder: $0.OptimisticSubmissionMeta.$_createMessage)
    ..aOM<TestGame>(2, _omitFieldNames ? '' : 'effective',
        subBuilder: TestGame.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TestOptimisticState clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TestOptimisticState copyWith(void Function(TestOptimisticState) updates) =>
      super.copyWith((message) => updates(message as TestOptimisticState))
          as TestOptimisticState;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use TestOptimisticState() / TestOptimisticState.new instead')
  static TestOptimisticState create() => TestOptimisticState._();
  static $pb.GeneratedMessage $_createMessage() => TestOptimisticState._();
  @$core.override
  TestOptimisticState createEmptyInstance() => TestOptimisticState._();
  @$core.pragma('dart2js:noInline')
  static TestOptimisticState getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<TestOptimisticState>(
          TestOptimisticState.$_createMessage);
  static TestOptimisticState? _defaultInstance;

  @$pb.TagNumber(1)
  $0.OptimisticSubmissionMeta get meta => $_getN(0);
  @$pb.TagNumber(1)
  set meta($0.OptimisticSubmissionMeta value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasMeta() => $_has(0);
  @$pb.TagNumber(1)
  void clearMeta() => $_clearField(1);
  @$pb.TagNumber(1)
  $0.OptimisticSubmissionMeta ensureMeta() => $_ensure(0);

  @$pb.TagNumber(2)
  TestGame get effective => $_getN(1);
  @$pb.TagNumber(2)
  set effective(TestGame value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasEffective() => $_has(1);
  @$pb.TagNumber(2)
  void clearEffective() => $_clearField(2);
  @$pb.TagNumber(2)
  TestGame ensureEffective() => $_ensure(1);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
