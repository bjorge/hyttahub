// This is a generated file - do not edit.
//
// Generated from optimistic_replay.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports
// ignore_for_file: unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use syncStatusDescriptor instead')
const SyncStatus$json = {
  '1': 'SyncStatus',
  '2': [
    {'1': 'SYNC_STATUS_SYNCED', '2': 0},
    {'1': 'SYNC_STATUS_PENDING', '2': 1},
    {'1': 'SYNC_STATUS_ERROR', '2': 2},
    {'1': 'SYNC_STATUS_TIMED_OUT', '2': 3},
    {'1': 'SYNC_STATUS_CONFLICT', '2': 4},
  ],
};

/// Descriptor for `SyncStatus`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List syncStatusDescriptor = $convert.base64Decode(
    'CgpTeW5jU3RhdHVzEhYKElNZTkNfU1RBVFVTX1NZTkNFRBAAEhcKE1NZTkNfU1RBVFVTX1BFTk'
    'RJTkcQARIVChFTWU5DX1NUQVRVU19FUlJPUhACEhkKFVNZTkNfU1RBVFVTX1RJTUVEX09VVBAD'
    'EhgKFFNZTkNfU1RBVFVTX0NPTkZMSUNUEAQ=');

@$core.Deprecated('Use optimisticBlocEventDescriptor instead')
const OptimisticBlocEvent$json = {
  '1': 'OptimisticBlocEvent',
  '2': [
    {
      '1': 'submit',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.OptimisticBlocEvent.SubmitEvent',
      '9': 0,
      '10': 'submit'
    },
    {
      '1': 'authoritative',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.OptimisticBlocEvent.AuthoritativeUpdated',
      '9': 0,
      '10': 'authoritative'
    },
    {
      '1': 'write_completed',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.OptimisticBlocEvent.WriteCompleted',
      '9': 0,
      '10': 'writeCompleted'
    },
    {
      '1': 'pending_timeout',
      '3': 4,
      '4': 1,
      '5': 11,
      '6': '.OptimisticBlocEvent.PendingTimeoutFired',
      '9': 0,
      '10': 'pendingTimeout'
    },
    {
      '1': 'indicator_decay',
      '3': 5,
      '4': 1,
      '5': 11,
      '6': '.OptimisticBlocEvent.IndicatorDecay',
      '9': 0,
      '10': 'indicatorDecay'
    },
    {
      '1': 'write_gate_timeout',
      '3': 6,
      '4': 1,
      '5': 11,
      '6': '.OptimisticBlocEvent.WriteGateTimeout',
      '9': 0,
      '10': 'writeGateTimeout'
    },
  ],
  '3': [
    OptimisticBlocEvent_SubmitEvent$json,
    OptimisticBlocEvent_AuthoritativeUpdated$json,
    OptimisticBlocEvent_WriteCompleted$json,
    OptimisticBlocEvent_PendingTimeoutFired$json,
    OptimisticBlocEvent_IndicatorDecay$json,
    OptimisticBlocEvent_WriteGateTimeout$json
  ],
  '8': [
    {'1': 'event_type'},
  ],
};

@$core.Deprecated('Use optimisticBlocEventDescriptor instead')
const OptimisticBlocEvent_SubmitEvent$json = {
  '1': 'SubmitEvent',
  '2': [
    {'1': 'event', '3': 1, '4': 1, '5': 12, '10': 'event'},
    {'1': 'await_echo', '3': 2, '4': 1, '5': 8, '10': 'awaitEcho'},
    {'1': 'report_errors', '3': 3, '4': 1, '5': 8, '10': 'reportErrors'},
    {'1': 'tag', '3': 4, '4': 1, '5': 9, '10': 'tag'},
  ],
};

@$core.Deprecated('Use optimisticBlocEventDescriptor instead')
const OptimisticBlocEvent_AuthoritativeUpdated$json = {
  '1': 'AuthoritativeUpdated',
};

@$core.Deprecated('Use optimisticBlocEventDescriptor instead')
const OptimisticBlocEvent_WriteCompleted$json = {
  '1': 'WriteCompleted',
  '2': [
    {'1': 'version', '3': 1, '4': 1, '5': 5, '10': 'version'},
    {'1': 'success', '3': 2, '4': 1, '5': 8, '10': 'success'},
    {'1': 'error_code', '3': 3, '4': 1, '5': 5, '10': 'errorCode'},
    {'1': 'version_taken', '3': 4, '4': 1, '5': 8, '10': 'versionTaken'},
  ],
};

@$core.Deprecated('Use optimisticBlocEventDescriptor instead')
const OptimisticBlocEvent_PendingTimeoutFired$json = {
  '1': 'PendingTimeoutFired',
  '2': [
    {'1': 'armed_seq', '3': 1, '4': 1, '5': 5, '10': 'armedSeq'},
  ],
};

@$core.Deprecated('Use optimisticBlocEventDescriptor instead')
const OptimisticBlocEvent_IndicatorDecay$json = {
  '1': 'IndicatorDecay',
  '2': [
    {'1': 'rollback_seq', '3': 1, '4': 1, '5': 5, '10': 'rollbackSeq'},
  ],
};

@$core.Deprecated('Use optimisticBlocEventDescriptor instead')
const OptimisticBlocEvent_WriteGateTimeout$json = {
  '1': 'WriteGateTimeout',
  '2': [
    {'1': 'version', '3': 1, '4': 1, '5': 5, '10': 'version'},
  ],
};

/// Descriptor for `OptimisticBlocEvent`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List optimisticBlocEventDescriptor = $convert.base64Decode(
    'ChNPcHRpbWlzdGljQmxvY0V2ZW50EjoKBnN1Ym1pdBgBIAEoCzIgLk9wdGltaXN0aWNCbG9jRX'
    'ZlbnQuU3VibWl0RXZlbnRIAFIGc3VibWl0ElEKDWF1dGhvcml0YXRpdmUYAiABKAsyKS5PcHRp'
    'bWlzdGljQmxvY0V2ZW50LkF1dGhvcml0YXRpdmVVcGRhdGVkSABSDWF1dGhvcml0YXRpdmUSTg'
    'oPd3JpdGVfY29tcGxldGVkGAMgASgLMiMuT3B0aW1pc3RpY0Jsb2NFdmVudC5Xcml0ZUNvbXBs'
    'ZXRlZEgAUg53cml0ZUNvbXBsZXRlZBJTCg9wZW5kaW5nX3RpbWVvdXQYBCABKAsyKC5PcHRpbW'
    'lzdGljQmxvY0V2ZW50LlBlbmRpbmdUaW1lb3V0RmlyZWRIAFIOcGVuZGluZ1RpbWVvdXQSTgoP'
    'aW5kaWNhdG9yX2RlY2F5GAUgASgLMiMuT3B0aW1pc3RpY0Jsb2NFdmVudC5JbmRpY2F0b3JEZW'
    'NheUgAUg5pbmRpY2F0b3JEZWNheRJVChJ3cml0ZV9nYXRlX3RpbWVvdXQYBiABKAsyJS5PcHRp'
    'bWlzdGljQmxvY0V2ZW50LldyaXRlR2F0ZVRpbWVvdXRIAFIQd3JpdGVHYXRlVGltZW91dBp5Cg'
    'tTdWJtaXRFdmVudBIUCgVldmVudBgBIAEoDFIFZXZlbnQSHQoKYXdhaXRfZWNobxgCIAEoCFIJ'
    'YXdhaXRFY2hvEiMKDXJlcG9ydF9lcnJvcnMYAyABKAhSDHJlcG9ydEVycm9ycxIQCgN0YWcYBC'
    'ABKAlSA3RhZxoWChRBdXRob3JpdGF0aXZlVXBkYXRlZBqIAQoOV3JpdGVDb21wbGV0ZWQSGAoH'
    'dmVyc2lvbhgBIAEoBVIHdmVyc2lvbhIYCgdzdWNjZXNzGAIgASgIUgdzdWNjZXNzEh0KCmVycm'
    '9yX2NvZGUYAyABKAVSCWVycm9yQ29kZRIjCg12ZXJzaW9uX3Rha2VuGAQgASgIUgx2ZXJzaW9u'
    'VGFrZW4aMgoTUGVuZGluZ1RpbWVvdXRGaXJlZBIbCglhcm1lZF9zZXEYASABKAVSCGFybWVkU2'
    'VxGjMKDkluZGljYXRvckRlY2F5EiEKDHJvbGxiYWNrX3NlcRgBIAEoBVILcm9sbGJhY2tTZXEa'
    'LAoQV3JpdGVHYXRlVGltZW91dBIYCgd2ZXJzaW9uGAEgASgFUgd2ZXJzaW9uQgwKCmV2ZW50X3'
    'R5cGU=');

@$core.Deprecated('Use pendingSubmissionDescriptor instead')
const PendingSubmission$json = {
  '1': 'PendingSubmission',
  '2': [
    {'1': 'version', '3': 1, '4': 1, '5': 5, '10': 'version'},
    {'1': 'encoded', '3': 2, '4': 1, '5': 9, '10': 'encoded'},
    {'1': 'optimistic', '3': 3, '4': 1, '5': 8, '10': 'optimistic'},
    {'1': 'report_errors', '3': 4, '4': 1, '5': 8, '10': 'reportErrors'},
    {'1': 'tag', '3': 5, '4': 1, '5': 9, '10': 'tag'},
    {'1': 'written', '3': 6, '4': 1, '5': 8, '10': 'written'},
  ],
};

/// Descriptor for `PendingSubmission`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List pendingSubmissionDescriptor = $convert.base64Decode(
    'ChFQZW5kaW5nU3VibWlzc2lvbhIYCgd2ZXJzaW9uGAEgASgFUgd2ZXJzaW9uEhgKB2VuY29kZW'
    'QYAiABKAlSB2VuY29kZWQSHgoKb3B0aW1pc3RpYxgDIAEoCFIKb3B0aW1pc3RpYxIjCg1yZXBv'
    'cnRfZXJyb3JzGAQgASgIUgxyZXBvcnRFcnJvcnMSEAoDdGFnGAUgASgJUgN0YWcSGAoHd3JpdH'
    'RlbhgGIAEoCFIHd3JpdHRlbg==');

@$core.Deprecated('Use optimisticSubmissionMetaDescriptor instead')
const OptimisticSubmissionMeta$json = {
  '1': 'OptimisticSubmissionMeta',
  '2': [
    {
      '1': 'status',
      '3': 1,
      '4': 1,
      '5': 14,
      '6': '.SyncStatus',
      '10': 'status'
    },
    {
      '1': 'pending',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.PendingSubmission',
      '10': 'pending'
    },
    {'1': 'error_code', '3': 3, '4': 1, '5': 5, '10': 'errorCode'},
    {'1': 'silent_error', '3': 4, '4': 1, '5': 8, '10': 'silentError'},
    {'1': 'rollback_seq', '3': 5, '4': 1, '5': 5, '10': 'rollbackSeq'},
    {'1': 'local_apply_seq', '3': 6, '4': 1, '5': 5, '10': 'localApplySeq'},
    {
      '1': 'authoritative_version',
      '3': 7,
      '4': 1,
      '5': 5,
      '10': 'authoritativeVersion'
    },
    {'1': 'is_predicted', '3': 8, '4': 1, '5': 8, '10': 'isPredicted'},
    {'1': 'rejected_seq', '3': 9, '4': 1, '5': 5, '10': 'rejectedSeq'},
  ],
};

/// Descriptor for `OptimisticSubmissionMeta`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List optimisticSubmissionMetaDescriptor = $convert.base64Decode(
    'ChhPcHRpbWlzdGljU3VibWlzc2lvbk1ldGESIwoGc3RhdHVzGAEgASgOMgsuU3luY1N0YXR1c1'
    'IGc3RhdHVzEiwKB3BlbmRpbmcYAiADKAsyEi5QZW5kaW5nU3VibWlzc2lvblIHcGVuZGluZxId'
    'CgplcnJvcl9jb2RlGAMgASgFUgllcnJvckNvZGUSIQoMc2lsZW50X2Vycm9yGAQgASgIUgtzaW'
    'xlbnRFcnJvchIhCgxyb2xsYmFja19zZXEYBSABKAVSC3JvbGxiYWNrU2VxEiYKD2xvY2FsX2Fw'
    'cGx5X3NlcRgGIAEoBVINbG9jYWxBcHBseVNlcRIzChVhdXRob3JpdGF0aXZlX3ZlcnNpb24YBy'
    'ABKAVSFGF1dGhvcml0YXRpdmVWZXJzaW9uEiEKDGlzX3ByZWRpY3RlZBgIIAEoCFILaXNQcmVk'
    'aWN0ZWQSIQoMcmVqZWN0ZWRfc2VxGAkgASgFUgtyZWplY3RlZFNlcQ==');

@$core.Deprecated('Use inactivityTimerEventDescriptor instead')
const InactivityTimerEvent$json = {
  '1': 'InactivityTimerEvent',
  '2': [
    {
      '1': 'input',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.InactivityTimerInput',
      '9': 0,
      '10': 'input'
    },
    {'1': 'extend', '3': 2, '4': 1, '5': 8, '9': 0, '10': 'extend'},
    {'1': 'tick', '3': 3, '4': 1, '5': 8, '9': 0, '10': 'tick'},
  ],
  '8': [
    {'1': 'event_type'},
  ],
};

/// Descriptor for `InactivityTimerEvent`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List inactivityTimerEventDescriptor = $convert.base64Decode(
    'ChRJbmFjdGl2aXR5VGltZXJFdmVudBItCgVpbnB1dBgBIAEoCzIVLkluYWN0aXZpdHlUaW1lck'
    'lucHV0SABSBWlucHV0EhgKBmV4dGVuZBgCIAEoCEgAUgZleHRlbmQSFAoEdGljaxgDIAEoCEgA'
    'UgR0aWNrQgwKCmV2ZW50X3R5cGU=');

@$core.Deprecated('Use inactivityTimerInputDescriptor instead')
const InactivityTimerInput$json = {
  '1': 'InactivityTimerInput',
  '2': [
    {'1': 'active', '3': 1, '4': 1, '5': 8, '10': 'active'},
    {'1': 'token', '3': 2, '4': 1, '5': 9, '10': 'token'},
    {'1': 'waiting_on_other', '3': 3, '4': 1, '5': 8, '10': 'waitingOnOther'},
    {'1': 'show_full', '3': 4, '4': 1, '5': 8, '10': 'showFull'},
    {'1': 'idle_ms', '3': 5, '4': 1, '5': 5, '10': 'idleMs'},
    {'1': 'countdown_ms', '3': 6, '4': 1, '5': 5, '10': 'countdownMs'},
    {'1': 'extension_ms', '3': 7, '4': 1, '5': 5, '10': 'extensionMs'},
  ],
};

/// Descriptor for `InactivityTimerInput`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List inactivityTimerInputDescriptor = $convert.base64Decode(
    'ChRJbmFjdGl2aXR5VGltZXJJbnB1dBIWCgZhY3RpdmUYASABKAhSBmFjdGl2ZRIUCgV0b2tlbh'
    'gCIAEoCVIFdG9rZW4SKAoQd2FpdGluZ19vbl9vdGhlchgDIAEoCFIOd2FpdGluZ09uT3RoZXIS'
    'GwoJc2hvd19mdWxsGAQgASgIUghzaG93RnVsbBIXCgdpZGxlX21zGAUgASgFUgZpZGxlTXMSIQ'
    'oMY291bnRkb3duX21zGAYgASgFUgtjb3VudGRvd25NcxIhCgxleHRlbnNpb25fbXMYByABKAVS'
    'C2V4dGVuc2lvbk1z');

@$core.Deprecated('Use inactivityTimerStateDescriptor instead')
const InactivityTimerState$json = {
  '1': 'InactivityTimerState',
  '2': [
    {
      '1': 'phase',
      '3': 1,
      '4': 1,
      '5': 14,
      '6': '.InactivityTimerState.Phase',
      '10': 'phase'
    },
    {
      '1': 'seconds_remaining',
      '3': 2,
      '4': 1,
      '5': 5,
      '10': 'secondsRemaining'
    },
    {'1': 'waited_ms', '3': 3, '4': 1, '5': 3, '10': 'waitedMs'},
    {
      '1': 'is_waiting_on_other',
      '3': 4,
      '4': 1,
      '5': 8,
      '10': 'isWaitingOnOther'
    },
    {'1': 'can_claim', '3': 5, '4': 1, '5': 8, '10': 'canClaim'},
    {'1': 'extension_ms', '3': 6, '4': 1, '5': 5, '10': 'extensionMs'},
  ],
  '4': [InactivityTimerState_Phase$json],
};

@$core.Deprecated('Use inactivityTimerStateDescriptor instead')
const InactivityTimerState_Phase$json = {
  '1': 'Phase',
  '2': [
    {'1': 'PHASE_HIDDEN', '2': 0},
    {'1': 'PHASE_COUNTING', '2': 1},
    {'1': 'PHASE_EXPIRED', '2': 2},
  ],
};

/// Descriptor for `InactivityTimerState`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List inactivityTimerStateDescriptor = $convert.base64Decode(
    'ChRJbmFjdGl2aXR5VGltZXJTdGF0ZRIxCgVwaGFzZRgBIAEoDjIbLkluYWN0aXZpdHlUaW1lcl'
    'N0YXRlLlBoYXNlUgVwaGFzZRIrChFzZWNvbmRzX3JlbWFpbmluZxgCIAEoBVIQc2Vjb25kc1Jl'
    'bWFpbmluZxIbCgl3YWl0ZWRfbXMYAyABKANSCHdhaXRlZE1zEi0KE2lzX3dhaXRpbmdfb25fb3'
    'RoZXIYBCABKAhSEGlzV2FpdGluZ09uT3RoZXISGwoJY2FuX2NsYWltGAUgASgIUghjYW5DbGFp'
    'bRIhCgxleHRlbnNpb25fbXMYBiABKAVSC2V4dGVuc2lvbk1zIkAKBVBoYXNlEhAKDFBIQVNFX0'
    'hJRERFThAAEhIKDlBIQVNFX0NPVU5USU5HEAESEQoNUEhBU0VfRVhQSVJFRBAC');
