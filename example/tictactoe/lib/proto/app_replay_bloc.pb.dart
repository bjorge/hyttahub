// This is a generated file - do not edit.
//
// Generated from app_replay_bloc.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:protobuf/protobuf.dart' as $pb;

import 'app_replay_bloc.pbenum.dart';

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

export 'app_replay_bloc.pbenum.dart';

/// The game itself, separate from the event log, so the optimistic bloc can
/// predict moves on it without copying the events map.
class TicTacToeGame extends $pb.GeneratedMessage {
  factory TicTacToeGame({
    $core.Iterable<$core.int>? board,
    $core.int? turn,
    $core.int? winner,
    GameStatus? status,
    $core.bool? vsBot,
    $core.int? gameCount,
    $core.int? xPlayerId,
    $core.int? oPlayerId,
    $core.bool? wonByTimeout,
    $fixnum.Int64? timeoutWaitedMs,
  }) {
    final result = TicTacToeGame._();
    if (board != null) result.board.addAll(board);
    if (turn != null) result.turn = turn;
    if (winner != null) result.winner = winner;
    if (status != null) result.status = status;
    if (vsBot != null) result.vsBot = vsBot;
    if (gameCount != null) result.gameCount = gameCount;
    if (xPlayerId != null) result.xPlayerId = xPlayerId;
    if (oPlayerId != null) result.oPlayerId = oPlayerId;
    if (wonByTimeout != null) result.wonByTimeout = wonByTimeout;
    if (timeoutWaitedMs != null) result.timeoutWaitedMs = timeoutWaitedMs;
    return result;
  }

  TicTacToeGame._();

  factory TicTacToeGame.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TicTacToeGame()..mergeFromBuffer(data, registry);
  factory TicTacToeGame.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TicTacToeGame()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TicTacToeGame',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'hyttahub.example.tictactoe'),
      createEmptyInstance: TicTacToeGame.$_createMessage)
    ..p<$core.int>(1, _omitFieldNames ? '' : 'board', $pb.PbFieldType.K3)
    ..aI(2, _omitFieldNames ? '' : 'turn')
    ..aI(3, _omitFieldNames ? '' : 'winner')
    ..aE<GameStatus>(4, _omitFieldNames ? '' : 'status',
        enumValues: GameStatus.values)
    ..aOB(5, _omitFieldNames ? '' : 'vsBot')
    ..aI(6, _omitFieldNames ? '' : 'gameCount')
    ..aI(7, _omitFieldNames ? '' : 'xPlayerId')
    ..aI(8, _omitFieldNames ? '' : 'oPlayerId')
    ..aOB(9, _omitFieldNames ? '' : 'wonByTimeout')
    ..aInt64(10, _omitFieldNames ? '' : 'timeoutWaitedMs')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TicTacToeGame clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TicTacToeGame copyWith(void Function(TicTacToeGame) updates) =>
      super.copyWith((message) => updates(message as TicTacToeGame))
          as TicTacToeGame;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TicTacToeGame() / TicTacToeGame.new instead')
  static TicTacToeGame create() => TicTacToeGame._();
  static $pb.GeneratedMessage $_createMessage() => TicTacToeGame._();
  @$core.override
  TicTacToeGame createEmptyInstance() => TicTacToeGame._();
  @$core.pragma('dart2js:noInline')
  static TicTacToeGame getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<TicTacToeGame>(
          TicTacToeGame.$_createMessage);
  static TicTacToeGame? _defaultInstance;

  /// Board state: 0 = empty, 1 = X, 2 = O
  /// Represented as a list of 9 integers (row-major)
  @$pb.TagNumber(1)
  $pb.PbList<$core.int> get board => $_getList(0);

  /// Whose turn is it? 1 = X, 2 = O
  @$pb.TagNumber(2)
  $core.int get turn => $_getIZ(1);
  @$pb.TagNumber(2)
  set turn($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTurn() => $_has(1);
  @$pb.TagNumber(2)
  void clearTurn() => $_clearField(2);

  /// Winner: 0 = none/ongoing, 1 = X, 2 = O, 3 = Draw
  @$pb.TagNumber(3)
  $core.int get winner => $_getIZ(2);
  @$pb.TagNumber(3)
  set winner($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasWinner() => $_has(2);
  @$pb.TagNumber(3)
  void clearWinner() => $_clearField(3);

  @$pb.TagNumber(4)
  GameStatus get status => $_getN(3);
  @$pb.TagNumber(4)
  set status(GameStatus value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasStatus() => $_has(3);
  @$pb.TagNumber(4)
  void clearStatus() => $_clearField(4);

  /// Whether this is a vs bot game
  @$pb.TagNumber(5)
  $core.bool get vsBot => $_getBF(4);
  @$pb.TagNumber(5)
  set vsBot($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasVsBot() => $_has(4);
  @$pb.TagNumber(5)
  void clearVsBot() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get gameCount => $_getIZ(5);
  @$pb.TagNumber(6)
  set gameCount($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasGameCount() => $_has(5);
  @$pb.TagNumber(6)
  void clearGameCount() => $_clearField(6);

  /// The site member IDs for X and O players
  @$pb.TagNumber(7)
  $core.int get xPlayerId => $_getIZ(6);
  @$pb.TagNumber(7)
  set xPlayerId($core.int value) => $_setSignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasXPlayerId() => $_has(6);
  @$pb.TagNumber(7)
  void clearXPlayerId() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.int get oPlayerId => $_getIZ(7);
  @$pb.TagNumber(8)
  set oPlayerId($core.int value) => $_setSignedInt32(7, value);
  @$pb.TagNumber(8)
  $core.bool hasOPlayerId() => $_has(7);
  @$pb.TagNumber(8)
  void clearOPlayerId() => $_clearField(8);

  /// Set when the game ended by a ClaimTimeoutWin.
  @$pb.TagNumber(9)
  $core.bool get wonByTimeout => $_getBF(8);
  @$pb.TagNumber(9)
  set wonByTimeout($core.bool value) => $_setBool(8, value);
  @$pb.TagNumber(9)
  $core.bool hasWonByTimeout() => $_has(8);
  @$pb.TagNumber(9)
  void clearWonByTimeout() => $_clearField(9);

  @$pb.TagNumber(10)
  $fixnum.Int64 get timeoutWaitedMs => $_getI64(9);
  @$pb.TagNumber(10)
  set timeoutWaitedMs($fixnum.Int64 value) => $_setInt64(9, value);
  @$pb.TagNumber(10)
  $core.bool hasTimeoutWaitedMs() => $_has(9);
  @$pb.TagNumber(10)
  void clearTimeoutWaitedMs() => $_clearField(10);
}

class AppReplayBlocState extends $pb.GeneratedMessage {
  factory AppReplayBlocState({
    $core.Iterable<$core.MapEntry<$core.int, $core.String>>? events,
    AppReplayStateEnum? state,
    $core.Iterable<$core.MapEntry<$core.int, $core.bool>>? activeMemberIds,
    TicTacToeGame? game,
  }) {
    final result = AppReplayBlocState._();
    if (events != null) result.events.addEntries(events);
    if (state != null) result.state = state;
    if (activeMemberIds != null)
      result.activeMemberIds.addEntries(activeMemberIds);
    if (game != null) result.game = game;
    return result;
  }

  AppReplayBlocState._();

  factory AppReplayBlocState.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppReplayBlocState()..mergeFromBuffer(data, registry);
  factory AppReplayBlocState.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AppReplayBlocState()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AppReplayBlocState',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'hyttahub.example.tictactoe'),
      createEmptyInstance: AppReplayBlocState.$_createMessage)
    ..m<$core.int, $core.String>(1, _omitFieldNames ? '' : 'events',
        entryClassName: 'AppReplayBlocState.EventsEntry',
        keyFieldType: $pb.PbFieldType.O3,
        valueFieldType: $pb.PbFieldType.OS,
        packageName: const $pb.PackageName('hyttahub.example.tictactoe'))
    ..aE<AppReplayStateEnum>(2, _omitFieldNames ? '' : 'state',
        enumValues: AppReplayStateEnum.values)
    ..m<$core.int, $core.bool>(10, _omitFieldNames ? '' : 'activeMemberIds',
        entryClassName: 'AppReplayBlocState.ActiveMemberIdsEntry',
        keyFieldType: $pb.PbFieldType.O3,
        valueFieldType: $pb.PbFieldType.OB,
        packageName: const $pb.PackageName('hyttahub.example.tictactoe'))
    ..aOM<TicTacToeGame>(13, _omitFieldNames ? '' : 'game',
        subBuilder: TicTacToeGame.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppReplayBlocState clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AppReplayBlocState copyWith(void Function(AppReplayBlocState) updates) =>
      super.copyWith((message) => updates(message as AppReplayBlocState))
          as AppReplayBlocState;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use AppReplayBlocState() / AppReplayBlocState.new instead')
  static AppReplayBlocState create() => AppReplayBlocState._();
  static $pb.GeneratedMessage $_createMessage() => AppReplayBlocState._();
  @$core.override
  AppReplayBlocState createEmptyInstance() => AppReplayBlocState._();
  @$core.pragma('dart2js:noInline')
  static AppReplayBlocState getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AppReplayBlocState>(
          AppReplayBlocState.$_createMessage);
  static AppReplayBlocState? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbMap<$core.int, $core.String> get events => $_getMap(0);

  @$pb.TagNumber(2)
  AppReplayStateEnum get state => $_getN(1);
  @$pb.TagNumber(2)
  set state(AppReplayStateEnum value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasState() => $_has(1);
  @$pb.TagNumber(2)
  void clearState() => $_clearField(2);

  /// Active site member IDs
  @$pb.TagNumber(10)
  $pb.PbMap<$core.int, $core.bool> get activeMemberIds => $_getMap(2);

  @$pb.TagNumber(13)
  TicTacToeGame get game => $_getN(3);
  @$pb.TagNumber(13)
  set game(TicTacToeGame value) => $_setField(13, value);
  @$pb.TagNumber(13)
  $core.bool hasGame() => $_has(3);
  @$pb.TagNumber(13)
  void clearGame() => $_clearField(13);
  @$pb.TagNumber(13)
  TicTacToeGame ensureGame() => $_ensure(3);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
