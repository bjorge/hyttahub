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

import 'package:protobuf/protobuf.dart' as $pb;

class SyncStatus extends $pb.ProtobufEnum {
  static const SyncStatus SYNC_STATUS_SYNCED =
      SyncStatus._(0, _omitEnumNames ? '' : 'SYNC_STATUS_SYNCED');
  static const SyncStatus SYNC_STATUS_PENDING =
      SyncStatus._(1, _omitEnumNames ? '' : 'SYNC_STATUS_PENDING');
  static const SyncStatus SYNC_STATUS_ERROR =
      SyncStatus._(2, _omitEnumNames ? '' : 'SYNC_STATUS_ERROR');
  static const SyncStatus SYNC_STATUS_TIMED_OUT =
      SyncStatus._(3, _omitEnumNames ? '' : 'SYNC_STATUS_TIMED_OUT');
  static const SyncStatus SYNC_STATUS_CONFLICT =
      SyncStatus._(4, _omitEnumNames ? '' : 'SYNC_STATUS_CONFLICT');

  static const $core.List<SyncStatus> values = <SyncStatus>[
    SYNC_STATUS_SYNCED,
    SYNC_STATUS_PENDING,
    SYNC_STATUS_ERROR,
    SYNC_STATUS_TIMED_OUT,
    SYNC_STATUS_CONFLICT,
  ];

  static final $core.List<SyncStatus?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 4);
  static SyncStatus? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const SyncStatus._(super.value, super.name);
}

class InactivityTimerState_Phase extends $pb.ProtobufEnum {
  static const InactivityTimerState_Phase PHASE_HIDDEN =
      InactivityTimerState_Phase._(0, _omitEnumNames ? '' : 'PHASE_HIDDEN');
  static const InactivityTimerState_Phase PHASE_COUNTING =
      InactivityTimerState_Phase._(1, _omitEnumNames ? '' : 'PHASE_COUNTING');
  static const InactivityTimerState_Phase PHASE_EXPIRED =
      InactivityTimerState_Phase._(2, _omitEnumNames ? '' : 'PHASE_EXPIRED');

  static const $core.List<InactivityTimerState_Phase> values =
      <InactivityTimerState_Phase>[
    PHASE_HIDDEN,
    PHASE_COUNTING,
    PHASE_EXPIRED,
  ];

  static final $core.List<InactivityTimerState_Phase?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 2);
  static InactivityTimerState_Phase? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const InactivityTimerState_Phase._(super.value, super.name);
}

const $core.bool _omitEnumNames =
    $core.bool.fromEnvironment('protobuf.omit_enum_names');
