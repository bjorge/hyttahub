// This is a generated file - do not edit.
//
// Generated from app_replay_bloc.proto.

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

@$core.Deprecated('Use appReplayStateEnumDescriptor instead')
const AppReplayStateEnum$json = {
  '1': 'AppReplayStateEnum',
  '2': [
    {'1': 'hydrating', '2': 0},
    {'1': 'listening', '2': 1},
    {'1': 'uninitializedListening', '2': 2},
    {'1': 'networkError', '2': 3},
    {'1': 'permissionDenied', '2': 4},
  ],
};

/// Descriptor for `AppReplayStateEnum`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List appReplayStateEnumDescriptor = $convert.base64Decode(
    'ChJBcHBSZXBsYXlTdGF0ZUVudW0SDQoJaHlkcmF0aW5nEAASDQoJbGlzdGVuaW5nEAESGgoWdW'
    '5pbml0aWFsaXplZExpc3RlbmluZxACEhAKDG5ldHdvcmtFcnJvchADEhQKEHBlcm1pc3Npb25E'
    'ZW5pZWQQBA==');

@$core.Deprecated('Use gameStatusDescriptor instead')
const GameStatus$json = {
  '1': 'GameStatus',
  '2': [
    {'1': 'notStarted', '2': 0},
    {'1': 'playing', '2': 1},
    {'1': 'gameOver', '2': 2},
  ],
};

/// Descriptor for `GameStatus`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List gameStatusDescriptor = $convert.base64Decode(
    'CgpHYW1lU3RhdHVzEg4KCm5vdFN0YXJ0ZWQQABILCgdwbGF5aW5nEAESDAoIZ2FtZU92ZXIQAg'
    '==');

@$core.Deprecated('Use ticTacToeGameDescriptor instead')
const TicTacToeGame$json = {
  '1': 'TicTacToeGame',
  '2': [
    {'1': 'board', '3': 1, '4': 3, '5': 5, '10': 'board'},
    {'1': 'turn', '3': 2, '4': 1, '5': 5, '10': 'turn'},
    {'1': 'winner', '3': 3, '4': 1, '5': 5, '10': 'winner'},
    {
      '1': 'status',
      '3': 4,
      '4': 1,
      '5': 14,
      '6': '.hyttahub.example.tictactoe.GameStatus',
      '10': 'status'
    },
    {'1': 'vs_bot', '3': 5, '4': 1, '5': 8, '10': 'vsBot'},
    {'1': 'game_count', '3': 6, '4': 1, '5': 5, '10': 'gameCount'},
    {'1': 'x_player_id', '3': 7, '4': 1, '5': 5, '10': 'xPlayerId'},
    {'1': 'o_player_id', '3': 8, '4': 1, '5': 5, '10': 'oPlayerId'},
    {'1': 'won_by_timeout', '3': 9, '4': 1, '5': 8, '10': 'wonByTimeout'},
    {
      '1': 'timeout_waited_ms',
      '3': 10,
      '4': 1,
      '5': 3,
      '10': 'timeoutWaitedMs'
    },
  ],
};

/// Descriptor for `TicTacToeGame`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List ticTacToeGameDescriptor = $convert.base64Decode(
    'Cg1UaWNUYWNUb2VHYW1lEhQKBWJvYXJkGAEgAygFUgVib2FyZBISCgR0dXJuGAIgASgFUgR0dX'
    'JuEhYKBndpbm5lchgDIAEoBVIGd2lubmVyEj4KBnN0YXR1cxgEIAEoDjImLmh5dHRhaHViLmV4'
    'YW1wbGUudGljdGFjdG9lLkdhbWVTdGF0dXNSBnN0YXR1cxIVCgZ2c19ib3QYBSABKAhSBXZzQm'
    '90Eh0KCmdhbWVfY291bnQYBiABKAVSCWdhbWVDb3VudBIeCgt4X3BsYXllcl9pZBgHIAEoBVIJ'
    'eFBsYXllcklkEh4KC29fcGxheWVyX2lkGAggASgFUglvUGxheWVySWQSJAoOd29uX2J5X3RpbW'
    'VvdXQYCSABKAhSDHdvbkJ5VGltZW91dBIqChF0aW1lb3V0X3dhaXRlZF9tcxgKIAEoA1IPdGlt'
    'ZW91dFdhaXRlZE1z');

@$core.Deprecated('Use appReplayBlocStateDescriptor instead')
const AppReplayBlocState$json = {
  '1': 'AppReplayBlocState',
  '2': [
    {
      '1': 'events',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.hyttahub.example.tictactoe.AppReplayBlocState.EventsEntry',
      '10': 'events'
    },
    {
      '1': 'state',
      '3': 2,
      '4': 1,
      '5': 14,
      '6': '.hyttahub.example.tictactoe.AppReplayStateEnum',
      '10': 'state'
    },
    {
      '1': 'active_member_ids',
      '3': 10,
      '4': 3,
      '5': 11,
      '6':
          '.hyttahub.example.tictactoe.AppReplayBlocState.ActiveMemberIdsEntry',
      '10': 'activeMemberIds'
    },
    {
      '1': 'game',
      '3': 13,
      '4': 1,
      '5': 11,
      '6': '.hyttahub.example.tictactoe.TicTacToeGame',
      '10': 'game'
    },
  ],
  '3': [
    AppReplayBlocState_EventsEntry$json,
    AppReplayBlocState_ActiveMemberIdsEntry$json
  ],
  '9': [
    {'1': 3, '2': 4},
    {'1': 4, '2': 5},
    {'1': 5, '2': 6},
    {'1': 7, '2': 8},
    {'1': 8, '2': 9},
    {'1': 9, '2': 10},
    {'1': 11, '2': 12},
    {'1': 12, '2': 13},
  ],
};

@$core.Deprecated('Use appReplayBlocStateDescriptor instead')
const AppReplayBlocState_EventsEntry$json = {
  '1': 'EventsEntry',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 5, '10': 'key'},
    {'1': 'value', '3': 2, '4': 1, '5': 9, '10': 'value'},
  ],
  '7': {'7': true},
};

@$core.Deprecated('Use appReplayBlocStateDescriptor instead')
const AppReplayBlocState_ActiveMemberIdsEntry$json = {
  '1': 'ActiveMemberIdsEntry',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 5, '10': 'key'},
    {'1': 'value', '3': 2, '4': 1, '5': 8, '10': 'value'},
  ],
  '7': {'7': true},
};

/// Descriptor for `AppReplayBlocState`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List appReplayBlocStateDescriptor = $convert.base64Decode(
    'ChJBcHBSZXBsYXlCbG9jU3RhdGUSUgoGZXZlbnRzGAEgAygLMjouaHl0dGFodWIuZXhhbXBsZS'
    '50aWN0YWN0b2UuQXBwUmVwbGF5QmxvY1N0YXRlLkV2ZW50c0VudHJ5UgZldmVudHMSRAoFc3Rh'
    'dGUYAiABKA4yLi5oeXR0YWh1Yi5leGFtcGxlLnRpY3RhY3RvZS5BcHBSZXBsYXlTdGF0ZUVudW'
    '1SBXN0YXRlEm8KEWFjdGl2ZV9tZW1iZXJfaWRzGAogAygLMkMuaHl0dGFodWIuZXhhbXBsZS50'
    'aWN0YWN0b2UuQXBwUmVwbGF5QmxvY1N0YXRlLkFjdGl2ZU1lbWJlcklkc0VudHJ5Ug9hY3Rpdm'
    'VNZW1iZXJJZHMSPQoEZ2FtZRgNIAEoCzIpLmh5dHRhaHViLmV4YW1wbGUudGljdGFjdG9lLlRp'
    'Y1RhY1RvZUdhbWVSBGdhbWUaOQoLRXZlbnRzRW50cnkSEAoDa2V5GAEgASgFUgNrZXkSFAoFdm'
    'FsdWUYAiABKAlSBXZhbHVlOgI4ARpCChRBY3RpdmVNZW1iZXJJZHNFbnRyeRIQCgNrZXkYASAB'
    'KAVSA2tleRIUCgV2YWx1ZRgCIAEoCFIFdmFsdWU6AjgBSgQIAxAESgQIBBAFSgQIBRAGSgQIBx'
    'AISgQICBAJSgQICRAKSgQICxAMSgQIDBAN');
