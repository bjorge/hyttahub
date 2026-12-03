// This is a generated file - do not edit.
//
// Generated from optimistic_test.proto.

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

@$core.Deprecated('Use testGameDescriptor instead')
const TestGame$json = {
  '1': 'TestGame',
  '2': [
    {'1': 'text', '3': 1, '4': 1, '5': 9, '10': 'text'},
    {'1': 'moves', '3': 2, '4': 1, '5': 5, '10': 'moves'},
  ],
};

/// Descriptor for `TestGame`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List testGameDescriptor = $convert.base64Decode(
    'CghUZXN0R2FtZRISCgR0ZXh0GAEgASgJUgR0ZXh0EhQKBW1vdmVzGAIgASgFUgVtb3Zlcw==');

@$core.Deprecated('Use testGameEventDescriptor instead')
const TestGameEvent$json = {
  '1': 'TestGameEvent',
  '2': [
    {'1': 'append', '3': 1, '4': 1, '5': 9, '10': 'append'},
    {'1': 'await_echo_policy', '3': 2, '4': 1, '5': 8, '10': 'awaitEchoPolicy'},
    {'1': 'reject', '3': 3, '4': 1, '5': 8, '10': 'reject'},
  ],
};

/// Descriptor for `TestGameEvent`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List testGameEventDescriptor = $convert.base64Decode(
    'Cg1UZXN0R2FtZUV2ZW50EhYKBmFwcGVuZBgBIAEoCVIGYXBwZW5kEioKEWF3YWl0X2VjaG9fcG'
    '9saWN5GAIgASgIUg9hd2FpdEVjaG9Qb2xpY3kSFgoGcmVqZWN0GAMgASgIUgZyZWplY3Q=');

@$core.Deprecated('Use testReplayStateDescriptor instead')
const TestReplayState$json = {
  '1': 'TestReplayState',
  '2': [
    {
      '1': 'events',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.TestReplayState.EventsEntry',
      '10': 'events'
    },
    {'1': 'game', '3': 2, '4': 1, '5': 11, '6': '.TestGame', '10': 'game'},
    {'1': 'game_type', '3': 3, '4': 1, '5': 9, '10': 'gameType'},
  ],
  '3': [TestReplayState_EventsEntry$json],
};

@$core.Deprecated('Use testReplayStateDescriptor instead')
const TestReplayState_EventsEntry$json = {
  '1': 'EventsEntry',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 5, '10': 'key'},
    {'1': 'value', '3': 2, '4': 1, '5': 9, '10': 'value'},
  ],
  '7': {'7': true},
};

/// Descriptor for `TestReplayState`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List testReplayStateDescriptor = $convert.base64Decode(
    'Cg9UZXN0UmVwbGF5U3RhdGUSNAoGZXZlbnRzGAEgAygLMhwuVGVzdFJlcGxheVN0YXRlLkV2ZW'
    '50c0VudHJ5UgZldmVudHMSHQoEZ2FtZRgCIAEoCzIJLlRlc3RHYW1lUgRnYW1lEhsKCWdhbWVf'
    'dHlwZRgDIAEoCVIIZ2FtZVR5cGUaOQoLRXZlbnRzRW50cnkSEAoDa2V5GAEgASgFUgNrZXkSFA'
    'oFdmFsdWUYAiABKAlSBXZhbHVlOgI4AQ==');

@$core.Deprecated('Use testOptimisticStateDescriptor instead')
const TestOptimisticState$json = {
  '1': 'TestOptimisticState',
  '2': [
    {
      '1': 'meta',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.OptimisticSubmissionMeta',
      '10': 'meta'
    },
    {
      '1': 'effective',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.TestGame',
      '10': 'effective'
    },
  ],
};

/// Descriptor for `TestOptimisticState`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List testOptimisticStateDescriptor = $convert.base64Decode(
    'ChNUZXN0T3B0aW1pc3RpY1N0YXRlEi0KBG1ldGEYASABKAsyGS5PcHRpbWlzdGljU3VibWlzc2'
    'lvbk1ldGFSBG1ldGESJwoJZWZmZWN0aXZlGAIgASgLMgkuVGVzdEdhbWVSCWVmZmVjdGl2ZQ==');
