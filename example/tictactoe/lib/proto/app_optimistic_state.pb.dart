// This is a generated file - do not edit.
//
// Generated from app_optimistic_state.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'app_replay_bloc.pb.dart' as $1;
import 'package:hyttahub/proto/optimistic_replay.pb.dart' as $0;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

/// State emitted by TicTacToe's optimistic bloc: the submission bookkeeping and
/// the game as the board should show it (authoritative + pending moves).
class AppOptimisticState extends $pb.GeneratedMessage {
  factory AppOptimisticState({
    $0.OptimisticSubmissionMeta? meta,
    $1.TicTacToeGame? effective,
  }) {
    final result = AppOptimisticState._();
    if (meta != null) result.meta = meta;
    if (effective != null) result.effective = effective;
    return result;
  }

  AppOptimisticState._();

  factory AppOptimisticState.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppOptimisticState()..mergeFromBuffer(data, registry);
  factory AppOptimisticState.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppOptimisticState()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AppOptimisticState',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'hyttahub.example.tictactoe'),
      createEmptyInstance: AppOptimisticState.$_createMessage)
    ..aOM<$0.OptimisticSubmissionMeta>(1, _omitFieldNames ? '' : 'meta',
        subBuilder: $0.OptimisticSubmissionMeta.$_createMessage)
    ..aOM<$1.TicTacToeGame>(2, _omitFieldNames ? '' : 'effective',
        subBuilder: $1.TicTacToeGame.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppOptimisticState clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppOptimisticState copyWith(void Function(AppOptimisticState) updates) =>
      super.copyWith((message) => updates(message as AppOptimisticState))
          as AppOptimisticState;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use AppOptimisticState() / AppOptimisticState.new instead')
  static AppOptimisticState create() => AppOptimisticState._();
  static $pb.GeneratedMessage $_createMessage() => AppOptimisticState._();
  @$core.override
  AppOptimisticState createEmptyInstance() => AppOptimisticState._();
  @$core.pragma('dart2js:noInline')
  static AppOptimisticState getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AppOptimisticState>(
          AppOptimisticState.$_createMessage);
  static AppOptimisticState? _defaultInstance;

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
  $1.TicTacToeGame get effective => $_getN(1);
  @$pb.TagNumber(2)
  set effective($1.TicTacToeGame value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasEffective() => $_has(1);
  @$pb.TagNumber(2)
  void clearEffective() => $_clearField(2);
  @$pb.TagNumber(2)
  $1.TicTacToeGame ensureEffective() => $_ensure(1);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
