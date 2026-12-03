// This is a generated file - do not edit.
//
// Generated from optimistic_replay.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:protobuf/protobuf.dart' as $pb;

import 'optimistic_replay.pbenum.dart';

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

export 'optimistic_replay.pbenum.dart';

class OptimisticBlocEvent_SubmitEvent extends $pb.GeneratedMessage {
  factory OptimisticBlocEvent_SubmitEvent({
    $core.List<$core.int>? event,
    $core.bool? awaitEcho,
    $core.bool? reportErrors,
    $core.String? tag,
  }) {
    final result = OptimisticBlocEvent_SubmitEvent._();
    if (event != null) result.event = event;
    if (awaitEcho != null) result.awaitEcho = awaitEcho;
    if (reportErrors != null) result.reportErrors = reportErrors;
    if (tag != null) result.tag = tag;
    return result;
  }

  OptimisticBlocEvent_SubmitEvent._();

  factory OptimisticBlocEvent_SubmitEvent.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OptimisticBlocEvent_SubmitEvent()..mergeFromBuffer(data, registry);
  factory OptimisticBlocEvent_SubmitEvent.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OptimisticBlocEvent_SubmitEvent()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OptimisticBlocEvent.SubmitEvent',
      createEmptyInstance: OptimisticBlocEvent_SubmitEvent.$_createMessage)
    ..a<$core.List<$core.int>>(
        1, _omitFieldNames ? '' : 'event', $pb.PbFieldType.OY)
    ..aOB(2, _omitFieldNames ? '' : 'awaitEcho')
    ..aOB(3, _omitFieldNames ? '' : 'reportErrors')
    ..aOS(4, _omitFieldNames ? '' : 'tag')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OptimisticBlocEvent_SubmitEvent clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OptimisticBlocEvent_SubmitEvent copyWith(
          void Function(OptimisticBlocEvent_SubmitEvent) updates) =>
      super.copyWith(
              (message) => updates(message as OptimisticBlocEvent_SubmitEvent))
          as OptimisticBlocEvent_SubmitEvent;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OptimisticBlocEvent_SubmitEvent() / OptimisticBlocEvent_SubmitEvent.new instead')
  static OptimisticBlocEvent_SubmitEvent create() =>
      OptimisticBlocEvent_SubmitEvent._();
  static $pb.GeneratedMessage $_createMessage() =>
      OptimisticBlocEvent_SubmitEvent._();
  @$core.override
  OptimisticBlocEvent_SubmitEvent createEmptyInstance() =>
      OptimisticBlocEvent_SubmitEvent._();
  @$core.pragma('dart2js:noInline')
  static OptimisticBlocEvent_SubmitEvent getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OptimisticBlocEvent_SubmitEvent>(
          OptimisticBlocEvent_SubmitEvent.$_createMessage);
  static OptimisticBlocEvent_SubmitEvent? _defaultInstance;

  @$pb.TagNumber(1)
  $core.List<$core.int> get event => $_getN(0);
  @$pb.TagNumber(1)
  set event($core.List<$core.int> value) => $_setBytes(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEvent() => $_has(0);
  @$pb.TagNumber(1)
  void clearEvent() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get awaitEcho => $_getBF(1);
  @$pb.TagNumber(2)
  set awaitEcho($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAwaitEcho() => $_has(1);
  @$pb.TagNumber(2)
  void clearAwaitEcho() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get reportErrors => $_getBF(2);
  @$pb.TagNumber(3)
  set reportErrors($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasReportErrors() => $_has(2);
  @$pb.TagNumber(3)
  void clearReportErrors() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get tag => $_getSZ(3);
  @$pb.TagNumber(4)
  set tag($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasTag() => $_has(3);
  @$pb.TagNumber(4)
  void clearTag() => $_clearField(4);
}

class OptimisticBlocEvent_AuthoritativeUpdated extends $pb.GeneratedMessage {
  factory OptimisticBlocEvent_AuthoritativeUpdated() =>
      OptimisticBlocEvent_AuthoritativeUpdated._();

  OptimisticBlocEvent_AuthoritativeUpdated._();

  factory OptimisticBlocEvent_AuthoritativeUpdated.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OptimisticBlocEvent_AuthoritativeUpdated()
        ..mergeFromBuffer(data, registry);
  factory OptimisticBlocEvent_AuthoritativeUpdated.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OptimisticBlocEvent_AuthoritativeUpdated()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OptimisticBlocEvent.AuthoritativeUpdated',
      createEmptyInstance:
          OptimisticBlocEvent_AuthoritativeUpdated.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OptimisticBlocEvent_AuthoritativeUpdated clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OptimisticBlocEvent_AuthoritativeUpdated copyWith(
          void Function(OptimisticBlocEvent_AuthoritativeUpdated) updates) =>
      super.copyWith((message) =>
              updates(message as OptimisticBlocEvent_AuthoritativeUpdated))
          as OptimisticBlocEvent_AuthoritativeUpdated;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OptimisticBlocEvent_AuthoritativeUpdated() / OptimisticBlocEvent_AuthoritativeUpdated.new instead')
  static OptimisticBlocEvent_AuthoritativeUpdated create() =>
      OptimisticBlocEvent_AuthoritativeUpdated._();
  static $pb.GeneratedMessage $_createMessage() =>
      OptimisticBlocEvent_AuthoritativeUpdated._();
  @$core.override
  OptimisticBlocEvent_AuthoritativeUpdated createEmptyInstance() =>
      OptimisticBlocEvent_AuthoritativeUpdated._();
  @$core.pragma('dart2js:noInline')
  static OptimisticBlocEvent_AuthoritativeUpdated getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<
              OptimisticBlocEvent_AuthoritativeUpdated>(
          OptimisticBlocEvent_AuthoritativeUpdated.$_createMessage);
  static OptimisticBlocEvent_AuthoritativeUpdated? _defaultInstance;
}

class OptimisticBlocEvent_WriteCompleted extends $pb.GeneratedMessage {
  factory OptimisticBlocEvent_WriteCompleted({
    $core.int? version,
    $core.bool? success,
    $core.int? errorCode,
    $core.bool? versionTaken,
  }) {
    final result = OptimisticBlocEvent_WriteCompleted._();
    if (version != null) result.version = version;
    if (success != null) result.success = success;
    if (errorCode != null) result.errorCode = errorCode;
    if (versionTaken != null) result.versionTaken = versionTaken;
    return result;
  }

  OptimisticBlocEvent_WriteCompleted._();

  factory OptimisticBlocEvent_WriteCompleted.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OptimisticBlocEvent_WriteCompleted()..mergeFromBuffer(data, registry);
  factory OptimisticBlocEvent_WriteCompleted.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OptimisticBlocEvent_WriteCompleted()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OptimisticBlocEvent.WriteCompleted',
      createEmptyInstance: OptimisticBlocEvent_WriteCompleted.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'version')
    ..aOB(2, _omitFieldNames ? '' : 'success')
    ..aI(3, _omitFieldNames ? '' : 'errorCode')
    ..aOB(4, _omitFieldNames ? '' : 'versionTaken')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OptimisticBlocEvent_WriteCompleted clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OptimisticBlocEvent_WriteCompleted copyWith(
          void Function(OptimisticBlocEvent_WriteCompleted) updates) =>
      super.copyWith((message) =>
              updates(message as OptimisticBlocEvent_WriteCompleted))
          as OptimisticBlocEvent_WriteCompleted;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OptimisticBlocEvent_WriteCompleted() / OptimisticBlocEvent_WriteCompleted.new instead')
  static OptimisticBlocEvent_WriteCompleted create() =>
      OptimisticBlocEvent_WriteCompleted._();
  static $pb.GeneratedMessage $_createMessage() =>
      OptimisticBlocEvent_WriteCompleted._();
  @$core.override
  OptimisticBlocEvent_WriteCompleted createEmptyInstance() =>
      OptimisticBlocEvent_WriteCompleted._();
  @$core.pragma('dart2js:noInline')
  static OptimisticBlocEvent_WriteCompleted getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OptimisticBlocEvent_WriteCompleted>(
          OptimisticBlocEvent_WriteCompleted.$_createMessage);
  static OptimisticBlocEvent_WriteCompleted? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get version => $_getIZ(0);
  @$pb.TagNumber(1)
  set version($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVersion() => $_has(0);
  @$pb.TagNumber(1)
  void clearVersion() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get success => $_getBF(1);
  @$pb.TagNumber(2)
  set success($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSuccess() => $_has(1);
  @$pb.TagNumber(2)
  void clearSuccess() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get errorCode => $_getIZ(2);
  @$pb.TagNumber(3)
  set errorCode($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasErrorCode() => $_has(2);
  @$pb.TagNumber(3)
  void clearErrorCode() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get versionTaken => $_getBF(3);
  @$pb.TagNumber(4)
  set versionTaken($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasVersionTaken() => $_has(3);
  @$pb.TagNumber(4)
  void clearVersionTaken() => $_clearField(4);
}

class OptimisticBlocEvent_PendingTimeoutFired extends $pb.GeneratedMessage {
  factory OptimisticBlocEvent_PendingTimeoutFired({
    $core.int? armedSeq,
  }) {
    final result = OptimisticBlocEvent_PendingTimeoutFired._();
    if (armedSeq != null) result.armedSeq = armedSeq;
    return result;
  }

  OptimisticBlocEvent_PendingTimeoutFired._();

  factory OptimisticBlocEvent_PendingTimeoutFired.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OptimisticBlocEvent_PendingTimeoutFired()
        ..mergeFromBuffer(data, registry);
  factory OptimisticBlocEvent_PendingTimeoutFired.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OptimisticBlocEvent_PendingTimeoutFired()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OptimisticBlocEvent.PendingTimeoutFired',
      createEmptyInstance:
          OptimisticBlocEvent_PendingTimeoutFired.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'armedSeq')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OptimisticBlocEvent_PendingTimeoutFired clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OptimisticBlocEvent_PendingTimeoutFired copyWith(
          void Function(OptimisticBlocEvent_PendingTimeoutFired) updates) =>
      super.copyWith((message) =>
              updates(message as OptimisticBlocEvent_PendingTimeoutFired))
          as OptimisticBlocEvent_PendingTimeoutFired;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OptimisticBlocEvent_PendingTimeoutFired() / OptimisticBlocEvent_PendingTimeoutFired.new instead')
  static OptimisticBlocEvent_PendingTimeoutFired create() =>
      OptimisticBlocEvent_PendingTimeoutFired._();
  static $pb.GeneratedMessage $_createMessage() =>
      OptimisticBlocEvent_PendingTimeoutFired._();
  @$core.override
  OptimisticBlocEvent_PendingTimeoutFired createEmptyInstance() =>
      OptimisticBlocEvent_PendingTimeoutFired._();
  @$core.pragma('dart2js:noInline')
  static OptimisticBlocEvent_PendingTimeoutFired getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<
              OptimisticBlocEvent_PendingTimeoutFired>(
          OptimisticBlocEvent_PendingTimeoutFired.$_createMessage);
  static OptimisticBlocEvent_PendingTimeoutFired? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get armedSeq => $_getIZ(0);
  @$pb.TagNumber(1)
  set armedSeq($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasArmedSeq() => $_has(0);
  @$pb.TagNumber(1)
  void clearArmedSeq() => $_clearField(1);
}

class OptimisticBlocEvent_IndicatorDecay extends $pb.GeneratedMessage {
  factory OptimisticBlocEvent_IndicatorDecay({
    $core.int? rollbackSeq,
  }) {
    final result = OptimisticBlocEvent_IndicatorDecay._();
    if (rollbackSeq != null) result.rollbackSeq = rollbackSeq;
    return result;
  }

  OptimisticBlocEvent_IndicatorDecay._();

  factory OptimisticBlocEvent_IndicatorDecay.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OptimisticBlocEvent_IndicatorDecay()..mergeFromBuffer(data, registry);
  factory OptimisticBlocEvent_IndicatorDecay.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OptimisticBlocEvent_IndicatorDecay()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OptimisticBlocEvent.IndicatorDecay',
      createEmptyInstance: OptimisticBlocEvent_IndicatorDecay.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'rollbackSeq')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OptimisticBlocEvent_IndicatorDecay clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OptimisticBlocEvent_IndicatorDecay copyWith(
          void Function(OptimisticBlocEvent_IndicatorDecay) updates) =>
      super.copyWith((message) =>
              updates(message as OptimisticBlocEvent_IndicatorDecay))
          as OptimisticBlocEvent_IndicatorDecay;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OptimisticBlocEvent_IndicatorDecay() / OptimisticBlocEvent_IndicatorDecay.new instead')
  static OptimisticBlocEvent_IndicatorDecay create() =>
      OptimisticBlocEvent_IndicatorDecay._();
  static $pb.GeneratedMessage $_createMessage() =>
      OptimisticBlocEvent_IndicatorDecay._();
  @$core.override
  OptimisticBlocEvent_IndicatorDecay createEmptyInstance() =>
      OptimisticBlocEvent_IndicatorDecay._();
  @$core.pragma('dart2js:noInline')
  static OptimisticBlocEvent_IndicatorDecay getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OptimisticBlocEvent_IndicatorDecay>(
          OptimisticBlocEvent_IndicatorDecay.$_createMessage);
  static OptimisticBlocEvent_IndicatorDecay? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get rollbackSeq => $_getIZ(0);
  @$pb.TagNumber(1)
  set rollbackSeq($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRollbackSeq() => $_has(0);
  @$pb.TagNumber(1)
  void clearRollbackSeq() => $_clearField(1);
}

/// Fired when a write abandoned by a pending timeout has held the write gate
/// for too long. Ignored if that write has settled in the meantime.
class OptimisticBlocEvent_WriteGateTimeout extends $pb.GeneratedMessage {
  factory OptimisticBlocEvent_WriteGateTimeout({
    $core.int? version,
  }) {
    final result = OptimisticBlocEvent_WriteGateTimeout._();
    if (version != null) result.version = version;
    return result;
  }

  OptimisticBlocEvent_WriteGateTimeout._();

  factory OptimisticBlocEvent_WriteGateTimeout.fromBuffer(
          $core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OptimisticBlocEvent_WriteGateTimeout()..mergeFromBuffer(data, registry);
  factory OptimisticBlocEvent_WriteGateTimeout.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OptimisticBlocEvent_WriteGateTimeout()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OptimisticBlocEvent.WriteGateTimeout',
      createEmptyInstance: OptimisticBlocEvent_WriteGateTimeout.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'version')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OptimisticBlocEvent_WriteGateTimeout clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OptimisticBlocEvent_WriteGateTimeout copyWith(
          void Function(OptimisticBlocEvent_WriteGateTimeout) updates) =>
      super.copyWith((message) =>
              updates(message as OptimisticBlocEvent_WriteGateTimeout))
          as OptimisticBlocEvent_WriteGateTimeout;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OptimisticBlocEvent_WriteGateTimeout() / OptimisticBlocEvent_WriteGateTimeout.new instead')
  static OptimisticBlocEvent_WriteGateTimeout create() =>
      OptimisticBlocEvent_WriteGateTimeout._();
  static $pb.GeneratedMessage $_createMessage() =>
      OptimisticBlocEvent_WriteGateTimeout._();
  @$core.override
  OptimisticBlocEvent_WriteGateTimeout createEmptyInstance() =>
      OptimisticBlocEvent_WriteGateTimeout._();
  @$core.pragma('dart2js:noInline')
  static OptimisticBlocEvent_WriteGateTimeout getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<
              OptimisticBlocEvent_WriteGateTimeout>(
          OptimisticBlocEvent_WriteGateTimeout.$_createMessage);
  static OptimisticBlocEvent_WriteGateTimeout? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get version => $_getIZ(0);
  @$pb.TagNumber(1)
  set version($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVersion() => $_has(0);
  @$pb.TagNumber(1)
  void clearVersion() => $_clearField(1);
}

enum OptimisticBlocEvent_EventType {
  submit,
  authoritative,
  writeCompleted,
  pendingTimeout,
  indicatorDecay,
  writeGateTimeout,
  notSet
}

class OptimisticBlocEvent extends $pb.GeneratedMessage {
  factory OptimisticBlocEvent({
    OptimisticBlocEvent_SubmitEvent? submit,
    OptimisticBlocEvent_AuthoritativeUpdated? authoritative,
    OptimisticBlocEvent_WriteCompleted? writeCompleted,
    OptimisticBlocEvent_PendingTimeoutFired? pendingTimeout,
    OptimisticBlocEvent_IndicatorDecay? indicatorDecay,
    OptimisticBlocEvent_WriteGateTimeout? writeGateTimeout,
  }) {
    final result = OptimisticBlocEvent._();
    if (submit != null) result.submit = submit;
    if (authoritative != null) result.authoritative = authoritative;
    if (writeCompleted != null) result.writeCompleted = writeCompleted;
    if (pendingTimeout != null) result.pendingTimeout = pendingTimeout;
    if (indicatorDecay != null) result.indicatorDecay = indicatorDecay;
    if (writeGateTimeout != null) result.writeGateTimeout = writeGateTimeout;
    return result;
  }

  OptimisticBlocEvent._();

  factory OptimisticBlocEvent.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OptimisticBlocEvent()..mergeFromBuffer(data, registry);
  factory OptimisticBlocEvent.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OptimisticBlocEvent()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, OptimisticBlocEvent_EventType>
      _OptimisticBlocEvent_EventTypeByTag = {
    1: OptimisticBlocEvent_EventType.submit,
    2: OptimisticBlocEvent_EventType.authoritative,
    3: OptimisticBlocEvent_EventType.writeCompleted,
    4: OptimisticBlocEvent_EventType.pendingTimeout,
    5: OptimisticBlocEvent_EventType.indicatorDecay,
    6: OptimisticBlocEvent_EventType.writeGateTimeout,
    0: OptimisticBlocEvent_EventType.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OptimisticBlocEvent',
      createEmptyInstance: OptimisticBlocEvent.$_createMessage)
    ..oo(0, [1, 2, 3, 4, 5, 6])
    ..aOM<OptimisticBlocEvent_SubmitEvent>(1, _omitFieldNames ? '' : 'submit',
        subBuilder: OptimisticBlocEvent_SubmitEvent.$_createMessage)
    ..aOM<OptimisticBlocEvent_AuthoritativeUpdated>(
        2, _omitFieldNames ? '' : 'authoritative',
        subBuilder: OptimisticBlocEvent_AuthoritativeUpdated.$_createMessage)
    ..aOM<OptimisticBlocEvent_WriteCompleted>(
        3, _omitFieldNames ? '' : 'writeCompleted',
        subBuilder: OptimisticBlocEvent_WriteCompleted.$_createMessage)
    ..aOM<OptimisticBlocEvent_PendingTimeoutFired>(
        4, _omitFieldNames ? '' : 'pendingTimeout',
        subBuilder: OptimisticBlocEvent_PendingTimeoutFired.$_createMessage)
    ..aOM<OptimisticBlocEvent_IndicatorDecay>(
        5, _omitFieldNames ? '' : 'indicatorDecay',
        subBuilder: OptimisticBlocEvent_IndicatorDecay.$_createMessage)
    ..aOM<OptimisticBlocEvent_WriteGateTimeout>(
        6, _omitFieldNames ? '' : 'writeGateTimeout',
        subBuilder: OptimisticBlocEvent_WriteGateTimeout.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OptimisticBlocEvent clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OptimisticBlocEvent copyWith(void Function(OptimisticBlocEvent) updates) =>
      super.copyWith((message) => updates(message as OptimisticBlocEvent))
          as OptimisticBlocEvent;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use OptimisticBlocEvent() / OptimisticBlocEvent.new instead')
  static OptimisticBlocEvent create() => OptimisticBlocEvent._();
  static $pb.GeneratedMessage $_createMessage() => OptimisticBlocEvent._();
  @$core.override
  OptimisticBlocEvent createEmptyInstance() => OptimisticBlocEvent._();
  @$core.pragma('dart2js:noInline')
  static OptimisticBlocEvent getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OptimisticBlocEvent>(
          OptimisticBlocEvent.$_createMessage);
  static OptimisticBlocEvent? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  @$pb.TagNumber(3)
  @$pb.TagNumber(4)
  @$pb.TagNumber(5)
  @$pb.TagNumber(6)
  OptimisticBlocEvent_EventType whichEventType() =>
      _OptimisticBlocEvent_EventTypeByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  @$pb.TagNumber(3)
  @$pb.TagNumber(4)
  @$pb.TagNumber(5)
  @$pb.TagNumber(6)
  void clearEventType() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  OptimisticBlocEvent_SubmitEvent get submit => $_getN(0);
  @$pb.TagNumber(1)
  set submit(OptimisticBlocEvent_SubmitEvent value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSubmit() => $_has(0);
  @$pb.TagNumber(1)
  void clearSubmit() => $_clearField(1);
  @$pb.TagNumber(1)
  OptimisticBlocEvent_SubmitEvent ensureSubmit() => $_ensure(0);

  @$pb.TagNumber(2)
  OptimisticBlocEvent_AuthoritativeUpdated get authoritative => $_getN(1);
  @$pb.TagNumber(2)
  set authoritative(OptimisticBlocEvent_AuthoritativeUpdated value) =>
      $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasAuthoritative() => $_has(1);
  @$pb.TagNumber(2)
  void clearAuthoritative() => $_clearField(2);
  @$pb.TagNumber(2)
  OptimisticBlocEvent_AuthoritativeUpdated ensureAuthoritative() => $_ensure(1);

  @$pb.TagNumber(3)
  OptimisticBlocEvent_WriteCompleted get writeCompleted => $_getN(2);
  @$pb.TagNumber(3)
  set writeCompleted(OptimisticBlocEvent_WriteCompleted value) =>
      $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasWriteCompleted() => $_has(2);
  @$pb.TagNumber(3)
  void clearWriteCompleted() => $_clearField(3);
  @$pb.TagNumber(3)
  OptimisticBlocEvent_WriteCompleted ensureWriteCompleted() => $_ensure(2);

  @$pb.TagNumber(4)
  OptimisticBlocEvent_PendingTimeoutFired get pendingTimeout => $_getN(3);
  @$pb.TagNumber(4)
  set pendingTimeout(OptimisticBlocEvent_PendingTimeoutFired value) =>
      $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasPendingTimeout() => $_has(3);
  @$pb.TagNumber(4)
  void clearPendingTimeout() => $_clearField(4);
  @$pb.TagNumber(4)
  OptimisticBlocEvent_PendingTimeoutFired ensurePendingTimeout() => $_ensure(3);

  @$pb.TagNumber(5)
  OptimisticBlocEvent_IndicatorDecay get indicatorDecay => $_getN(4);
  @$pb.TagNumber(5)
  set indicatorDecay(OptimisticBlocEvent_IndicatorDecay value) =>
      $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasIndicatorDecay() => $_has(4);
  @$pb.TagNumber(5)
  void clearIndicatorDecay() => $_clearField(5);
  @$pb.TagNumber(5)
  OptimisticBlocEvent_IndicatorDecay ensureIndicatorDecay() => $_ensure(4);

  @$pb.TagNumber(6)
  OptimisticBlocEvent_WriteGateTimeout get writeGateTimeout => $_getN(5);
  @$pb.TagNumber(6)
  set writeGateTimeout(OptimisticBlocEvent_WriteGateTimeout value) =>
      $_setField(6, value);
  @$pb.TagNumber(6)
  $core.bool hasWriteGateTimeout() => $_has(5);
  @$pb.TagNumber(6)
  void clearWriteGateTimeout() => $_clearField(6);
  @$pb.TagNumber(6)
  OptimisticBlocEvent_WriteGateTimeout ensureWriteGateTimeout() => $_ensure(5);
}

class PendingSubmission extends $pb.GeneratedMessage {
  factory PendingSubmission({
    $core.int? version,
    $core.String? encoded,
    $core.bool? optimistic,
    $core.bool? reportErrors,
    $core.String? tag,
    $core.bool? written,
  }) {
    final result = PendingSubmission._();
    if (version != null) result.version = version;
    if (encoded != null) result.encoded = encoded;
    if (optimistic != null) result.optimistic = optimistic;
    if (reportErrors != null) result.reportErrors = reportErrors;
    if (tag != null) result.tag = tag;
    if (written != null) result.written = written;
    return result;
  }

  PendingSubmission._();

  factory PendingSubmission.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PendingSubmission()..mergeFromBuffer(data, registry);
  factory PendingSubmission.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PendingSubmission()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PendingSubmission',
      createEmptyInstance: PendingSubmission.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'version')
    ..aOS(2, _omitFieldNames ? '' : 'encoded')
    ..aOB(3, _omitFieldNames ? '' : 'optimistic')
    ..aOB(4, _omitFieldNames ? '' : 'reportErrors')
    ..aOS(5, _omitFieldNames ? '' : 'tag')
    ..aOB(6, _omitFieldNames ? '' : 'written')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PendingSubmission clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PendingSubmission copyWith(void Function(PendingSubmission) updates) =>
      super.copyWith((message) => updates(message as PendingSubmission))
          as PendingSubmission;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use PendingSubmission() / PendingSubmission.new instead')
  static PendingSubmission create() => PendingSubmission._();
  static $pb.GeneratedMessage $_createMessage() => PendingSubmission._();
  @$core.override
  PendingSubmission createEmptyInstance() => PendingSubmission._();
  @$core.pragma('dart2js:noInline')
  static PendingSubmission getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<PendingSubmission>(
          PendingSubmission.$_createMessage);
  static PendingSubmission? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get version => $_getIZ(0);
  @$pb.TagNumber(1)
  set version($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVersion() => $_has(0);
  @$pb.TagNumber(1)
  void clearVersion() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get encoded => $_getSZ(1);
  @$pb.TagNumber(2)
  set encoded($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasEncoded() => $_has(1);
  @$pb.TagNumber(2)
  void clearEncoded() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get optimistic => $_getBF(2);
  @$pb.TagNumber(3)
  set optimistic($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasOptimistic() => $_has(2);
  @$pb.TagNumber(3)
  void clearOptimistic() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get reportErrors => $_getBF(3);
  @$pb.TagNumber(4)
  set reportErrors($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasReportErrors() => $_has(3);
  @$pb.TagNumber(4)
  void clearReportErrors() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get tag => $_getSZ(4);
  @$pb.TagNumber(5)
  set tag($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasTag() => $_has(4);
  @$pb.TagNumber(5)
  void clearTag() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.bool get written => $_getBF(5);
  @$pb.TagNumber(6)
  set written($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(6)
  $core.bool hasWritten() => $_has(5);
  @$pb.TagNumber(6)
  void clearWritten() => $_clearField(6);
}

class OptimisticSubmissionMeta extends $pb.GeneratedMessage {
  factory OptimisticSubmissionMeta({
    SyncStatus? status,
    $core.Iterable<PendingSubmission>? pending,
    $core.int? errorCode,
    $core.bool? silentError,
    $core.int? rollbackSeq,
    $core.int? localApplySeq,
    $core.int? authoritativeVersion,
    $core.bool? isPredicted,
    $core.int? rejectedSeq,
  }) {
    final result = OptimisticSubmissionMeta._();
    if (status != null) result.status = status;
    if (pending != null) result.pending.addAll(pending);
    if (errorCode != null) result.errorCode = errorCode;
    if (silentError != null) result.silentError = silentError;
    if (rollbackSeq != null) result.rollbackSeq = rollbackSeq;
    if (localApplySeq != null) result.localApplySeq = localApplySeq;
    if (authoritativeVersion != null)
      result.authoritativeVersion = authoritativeVersion;
    if (isPredicted != null) result.isPredicted = isPredicted;
    if (rejectedSeq != null) result.rejectedSeq = rejectedSeq;
    return result;
  }

  OptimisticSubmissionMeta._();

  factory OptimisticSubmissionMeta.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OptimisticSubmissionMeta()..mergeFromBuffer(data, registry);
  factory OptimisticSubmissionMeta.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      OptimisticSubmissionMeta()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OptimisticSubmissionMeta',
      createEmptyInstance: OptimisticSubmissionMeta.$_createMessage)
    ..aE<SyncStatus>(1, _omitFieldNames ? '' : 'status',
        enumValues: SyncStatus.values)
    ..pPM<PendingSubmission>(2, _omitFieldNames ? '' : 'pending',
        subBuilder: PendingSubmission.$_createMessage)
    ..aI(3, _omitFieldNames ? '' : 'errorCode')
    ..aOB(4, _omitFieldNames ? '' : 'silentError')
    ..aI(5, _omitFieldNames ? '' : 'rollbackSeq')
    ..aI(6, _omitFieldNames ? '' : 'localApplySeq')
    ..aI(7, _omitFieldNames ? '' : 'authoritativeVersion')
    ..aOB(8, _omitFieldNames ? '' : 'isPredicted')
    ..aI(9, _omitFieldNames ? '' : 'rejectedSeq')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OptimisticSubmissionMeta clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OptimisticSubmissionMeta copyWith(
          void Function(OptimisticSubmissionMeta) updates) =>
      super.copyWith((message) => updates(message as OptimisticSubmissionMeta))
          as OptimisticSubmissionMeta;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use OptimisticSubmissionMeta() / OptimisticSubmissionMeta.new instead')
  static OptimisticSubmissionMeta create() => OptimisticSubmissionMeta._();
  static $pb.GeneratedMessage $_createMessage() => OptimisticSubmissionMeta._();
  @$core.override
  OptimisticSubmissionMeta createEmptyInstance() =>
      OptimisticSubmissionMeta._();
  @$core.pragma('dart2js:noInline')
  static OptimisticSubmissionMeta getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OptimisticSubmissionMeta>(
          OptimisticSubmissionMeta.$_createMessage);
  static OptimisticSubmissionMeta? _defaultInstance;

  @$pb.TagNumber(1)
  SyncStatus get status => $_getN(0);
  @$pb.TagNumber(1)
  set status(SyncStatus value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasStatus() => $_has(0);
  @$pb.TagNumber(1)
  void clearStatus() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<PendingSubmission> get pending => $_getList(1);

  @$pb.TagNumber(3)
  $core.int get errorCode => $_getIZ(2);
  @$pb.TagNumber(3)
  set errorCode($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasErrorCode() => $_has(2);
  @$pb.TagNumber(3)
  void clearErrorCode() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get silentError => $_getBF(3);
  @$pb.TagNumber(4)
  set silentError($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasSilentError() => $_has(3);
  @$pb.TagNumber(4)
  void clearSilentError() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get rollbackSeq => $_getIZ(4);
  @$pb.TagNumber(5)
  set rollbackSeq($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasRollbackSeq() => $_has(4);
  @$pb.TagNumber(5)
  void clearRollbackSeq() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get localApplySeq => $_getIZ(5);
  @$pb.TagNumber(6)
  set localApplySeq($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasLocalApplySeq() => $_has(5);
  @$pb.TagNumber(6)
  void clearLocalApplySeq() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.int get authoritativeVersion => $_getIZ(6);
  @$pb.TagNumber(7)
  set authoritativeVersion($core.int value) => $_setSignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasAuthoritativeVersion() => $_has(6);
  @$pb.TagNumber(7)
  void clearAuthoritativeVersion() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.bool get isPredicted => $_getBF(7);
  @$pb.TagNumber(8)
  set isPredicted($core.bool value) => $_setBool(7, value);
  @$pb.TagNumber(8)
  $core.bool hasIsPredicted() => $_has(7);
  @$pb.TagNumber(8)
  void clearIsPredicted() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.int get rejectedSeq => $_getIZ(8);
  @$pb.TagNumber(9)
  set rejectedSeq($core.int value) => $_setSignedInt32(8, value);
  @$pb.TagNumber(9)
  $core.bool hasRejectedSeq() => $_has(8);
  @$pb.TagNumber(9)
  void clearRejectedSeq() => $_clearField(9);
}

enum InactivityTimerEvent_EventType { input, extend, tick, notSet }

class InactivityTimerEvent extends $pb.GeneratedMessage {
  factory InactivityTimerEvent({
    InactivityTimerInput? input,
    $core.bool? extend,
    $core.bool? tick,
  }) {
    final result = InactivityTimerEvent._();
    if (input != null) result.input = input;
    if (extend != null) result.extend = extend;
    if (tick != null) result.tick = tick;
    return result;
  }

  InactivityTimerEvent._();

  factory InactivityTimerEvent.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      InactivityTimerEvent()..mergeFromBuffer(data, registry);
  factory InactivityTimerEvent.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      InactivityTimerEvent()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, InactivityTimerEvent_EventType>
      _InactivityTimerEvent_EventTypeByTag = {
    1: InactivityTimerEvent_EventType.input,
    2: InactivityTimerEvent_EventType.extend,
    3: InactivityTimerEvent_EventType.tick,
    0: InactivityTimerEvent_EventType.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'InactivityTimerEvent',
      createEmptyInstance: InactivityTimerEvent.$_createMessage)
    ..oo(0, [1, 2, 3])
    ..aOM<InactivityTimerInput>(1, _omitFieldNames ? '' : 'input',
        subBuilder: InactivityTimerInput.$_createMessage)
    ..aOB(2, _omitFieldNames ? '' : 'extend')
    ..aOB(3, _omitFieldNames ? '' : 'tick')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  InactivityTimerEvent clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  InactivityTimerEvent copyWith(void Function(InactivityTimerEvent) updates) =>
      super.copyWith((message) => updates(message as InactivityTimerEvent))
          as InactivityTimerEvent;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use InactivityTimerEvent() / InactivityTimerEvent.new instead')
  static InactivityTimerEvent create() => InactivityTimerEvent._();
  static $pb.GeneratedMessage $_createMessage() => InactivityTimerEvent._();
  @$core.override
  InactivityTimerEvent createEmptyInstance() => InactivityTimerEvent._();
  @$core.pragma('dart2js:noInline')
  static InactivityTimerEvent getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<InactivityTimerEvent>(
          InactivityTimerEvent.$_createMessage);
  static InactivityTimerEvent? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  @$pb.TagNumber(3)
  InactivityTimerEvent_EventType whichEventType() =>
      _InactivityTimerEvent_EventTypeByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  @$pb.TagNumber(3)
  void clearEventType() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  InactivityTimerInput get input => $_getN(0);
  @$pb.TagNumber(1)
  set input(InactivityTimerInput value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasInput() => $_has(0);
  @$pb.TagNumber(1)
  void clearInput() => $_clearField(1);
  @$pb.TagNumber(1)
  InactivityTimerInput ensureInput() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.bool get extend => $_getBF(1);
  @$pb.TagNumber(2)
  set extend($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasExtend() => $_has(1);
  @$pb.TagNumber(2)
  void clearExtend() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get tick => $_getBF(2);
  @$pb.TagNumber(3)
  set tick($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTick() => $_has(2);
  @$pb.TagNumber(3)
  void clearTick() => $_clearField(3);
}

class InactivityTimerInput extends $pb.GeneratedMessage {
  factory InactivityTimerInput({
    $core.bool? active,
    $core.String? token,
    $core.bool? waitingOnOther,
    $core.bool? showFull,
    $core.int? idleMs,
    $core.int? countdownMs,
    $core.int? extensionMs,
  }) {
    final result = InactivityTimerInput._();
    if (active != null) result.active = active;
    if (token != null) result.token = token;
    if (waitingOnOther != null) result.waitingOnOther = waitingOnOther;
    if (showFull != null) result.showFull = showFull;
    if (idleMs != null) result.idleMs = idleMs;
    if (countdownMs != null) result.countdownMs = countdownMs;
    if (extensionMs != null) result.extensionMs = extensionMs;
    return result;
  }

  InactivityTimerInput._();

  factory InactivityTimerInput.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      InactivityTimerInput()..mergeFromBuffer(data, registry);
  factory InactivityTimerInput.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      InactivityTimerInput()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'InactivityTimerInput',
      createEmptyInstance: InactivityTimerInput.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'active')
    ..aOS(2, _omitFieldNames ? '' : 'token')
    ..aOB(3, _omitFieldNames ? '' : 'waitingOnOther')
    ..aOB(4, _omitFieldNames ? '' : 'showFull')
    ..aI(5, _omitFieldNames ? '' : 'idleMs')
    ..aI(6, _omitFieldNames ? '' : 'countdownMs')
    ..aI(7, _omitFieldNames ? '' : 'extensionMs')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  InactivityTimerInput clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  InactivityTimerInput copyWith(void Function(InactivityTimerInput) updates) =>
      super.copyWith((message) => updates(message as InactivityTimerInput))
          as InactivityTimerInput;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use InactivityTimerInput() / InactivityTimerInput.new instead')
  static InactivityTimerInput create() => InactivityTimerInput._();
  static $pb.GeneratedMessage $_createMessage() => InactivityTimerInput._();
  @$core.override
  InactivityTimerInput createEmptyInstance() => InactivityTimerInput._();
  @$core.pragma('dart2js:noInline')
  static InactivityTimerInput getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<InactivityTimerInput>(
          InactivityTimerInput.$_createMessage);
  static InactivityTimerInput? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get active => $_getBF(0);
  @$pb.TagNumber(1)
  set active($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasActive() => $_has(0);
  @$pb.TagNumber(1)
  void clearActive() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get token => $_getSZ(1);
  @$pb.TagNumber(2)
  set token($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasToken() => $_has(1);
  @$pb.TagNumber(2)
  void clearToken() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get waitingOnOther => $_getBF(2);
  @$pb.TagNumber(3)
  set waitingOnOther($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasWaitingOnOther() => $_has(2);
  @$pb.TagNumber(3)
  void clearWaitingOnOther() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get showFull => $_getBF(3);
  @$pb.TagNumber(4)
  set showFull($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasShowFull() => $_has(3);
  @$pb.TagNumber(4)
  void clearShowFull() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get idleMs => $_getIZ(4);
  @$pb.TagNumber(5)
  set idleMs($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasIdleMs() => $_has(4);
  @$pb.TagNumber(5)
  void clearIdleMs() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get countdownMs => $_getIZ(5);
  @$pb.TagNumber(6)
  set countdownMs($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasCountdownMs() => $_has(5);
  @$pb.TagNumber(6)
  void clearCountdownMs() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.int get extensionMs => $_getIZ(6);
  @$pb.TagNumber(7)
  set extensionMs($core.int value) => $_setSignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasExtensionMs() => $_has(6);
  @$pb.TagNumber(7)
  void clearExtensionMs() => $_clearField(7);
}

class InactivityTimerState extends $pb.GeneratedMessage {
  factory InactivityTimerState({
    InactivityTimerState_Phase? phase,
    $core.int? secondsRemaining,
    $fixnum.Int64? waitedMs,
    $core.bool? isWaitingOnOther,
    $core.bool? canClaim,
    $core.int? extensionMs,
  }) {
    final result = InactivityTimerState._();
    if (phase != null) result.phase = phase;
    if (secondsRemaining != null) result.secondsRemaining = secondsRemaining;
    if (waitedMs != null) result.waitedMs = waitedMs;
    if (isWaitingOnOther != null) result.isWaitingOnOther = isWaitingOnOther;
    if (canClaim != null) result.canClaim = canClaim;
    if (extensionMs != null) result.extensionMs = extensionMs;
    return result;
  }

  InactivityTimerState._();

  factory InactivityTimerState.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      InactivityTimerState()..mergeFromBuffer(data, registry);
  factory InactivityTimerState.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      InactivityTimerState()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'InactivityTimerState',
      createEmptyInstance: InactivityTimerState.$_createMessage)
    ..aE<InactivityTimerState_Phase>(1, _omitFieldNames ? '' : 'phase',
        enumValues: InactivityTimerState_Phase.values)
    ..aI(2, _omitFieldNames ? '' : 'secondsRemaining')
    ..aInt64(3, _omitFieldNames ? '' : 'waitedMs')
    ..aOB(4, _omitFieldNames ? '' : 'isWaitingOnOther')
    ..aOB(5, _omitFieldNames ? '' : 'canClaim')
    ..aI(6, _omitFieldNames ? '' : 'extensionMs')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  InactivityTimerState clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  InactivityTimerState copyWith(void Function(InactivityTimerState) updates) =>
      super.copyWith((message) => updates(message as InactivityTimerState))
          as InactivityTimerState;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use InactivityTimerState() / InactivityTimerState.new instead')
  static InactivityTimerState create() => InactivityTimerState._();
  static $pb.GeneratedMessage $_createMessage() => InactivityTimerState._();
  @$core.override
  InactivityTimerState createEmptyInstance() => InactivityTimerState._();
  @$core.pragma('dart2js:noInline')
  static InactivityTimerState getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<InactivityTimerState>(
          InactivityTimerState.$_createMessage);
  static InactivityTimerState? _defaultInstance;

  @$pb.TagNumber(1)
  InactivityTimerState_Phase get phase => $_getN(0);
  @$pb.TagNumber(1)
  set phase(InactivityTimerState_Phase value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasPhase() => $_has(0);
  @$pb.TagNumber(1)
  void clearPhase() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get secondsRemaining => $_getIZ(1);
  @$pb.TagNumber(2)
  set secondsRemaining($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSecondsRemaining() => $_has(1);
  @$pb.TagNumber(2)
  void clearSecondsRemaining() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get waitedMs => $_getI64(2);
  @$pb.TagNumber(3)
  set waitedMs($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasWaitedMs() => $_has(2);
  @$pb.TagNumber(3)
  void clearWaitedMs() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get isWaitingOnOther => $_getBF(3);
  @$pb.TagNumber(4)
  set isWaitingOnOther($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasIsWaitingOnOther() => $_has(3);
  @$pb.TagNumber(4)
  void clearIsWaitingOnOther() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.bool get canClaim => $_getBF(4);
  @$pb.TagNumber(5)
  set canClaim($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasCanClaim() => $_has(4);
  @$pb.TagNumber(5)
  void clearCanClaim() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get extensionMs => $_getIZ(5);
  @$pb.TagNumber(6)
  set extensionMs($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasExtensionMs() => $_has(5);
  @$pb.TagNumber(6)
  void clearExtensionMs() => $_clearField(6);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
