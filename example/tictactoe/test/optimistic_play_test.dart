// Copyright (c) 2026 bjorge
//
// End to end on in-memory storage: the real AppReplayBloc and SiteReplayBloc,
// the AppOptimisticBloc writing through StorageEventWriter, and the bot.
// Real async throughout (Bloc.close() never completes inside fakeAsync).

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:hyttahub/collection_paths.dart';
import 'package:hyttahub/hyttahub_options.dart';
import 'package:hyttahub/proto/allowed_emails_bloc.pb.dart';
import 'package:hyttahub/proto/auth_bloc.pb.dart';
import 'package:hyttahub/proto/common_blocs.pb.dart';
import 'package:hyttahub/proto/hyttahub_implementation.pb.dart';
import 'package:hyttahub/proto/site_events.pb.dart';
import 'package:hyttahub/site_blocs/site_replay_bloc.dart';
import 'package:hyttahub/storage/base_hyttahub_storage.dart';
import 'package:hyttahub/storage/hyttahub_storage_factory.dart';
import 'package:hyttahub/utilities/app_wrapper_util.dart';
import 'package:tictactoe/app_blocs/app_optimistic_bloc.dart';
import 'package:tictactoe/app_blocs/app_replay_bloc.dart';
import 'package:tictactoe/app_blocs/tictactoe_bot.dart';

const me = 'x@example.com';
const myId = 1;

class MemoryStorage implements Storage {
  final Map<String, dynamic> _data = {};
  @override
  dynamic read(String key) => _data[key];
  @override
  Future<void> write(String key, dynamic value) async => _data[key] = value;
  @override
  Future<void> delete(String key) async => _data.remove(key);
  @override
  Future<void> clear() async => _data.clear();
  @override
  Future<void> close() async {}
}

class ValueCubit<T> extends Cubit<T> {
  ValueCubit(super.initialState);
}

class FailingWriter extends EventWriter {
  @override
  Future<void> write({
    required String siteId,
    required int version,
    required String encoded,
  }) async => throw StateError('offline');

  @override
  CommonSubmitBlocState_ErrorCode errorCodeFor(Object error) =>
      CommonSubmitBlocState_ErrorCode.networkError;

  @override
  Future<String?> readVersion({
    required String siteId,
    required int version,
  }) async => null;

  @override
  Future<void> reconnectRealtime() async {}
}

BaseHyttaHubStorage get storage =>
    HyttaHubStorageFactory.getStorage(StorageEnum.memory);

var _siteCounter = 0;

/// One site with its blocs, seeded with [events] (author, event) from v1.
class Site {
  Site(List<(int, SiteEvent)> events, {EventWriter? writer})
    : siteId =
          'site-${_siteCounter++}-${DateTime.now().microsecondsSinceEpoch}',
      _writer = writer;

  final String siteId;
  final EventWriter? _writer;
  late final AppReplayBloc appReplay;
  late final SiteReplayBloc siteReplay;
  late final AppOptimisticBloc optimistic;

  Future<void> seed(List<(int, SiteEvent)> events) async {
    var version = 0;
    for (final (author, event) in events) {
      version++;
      event
        ..version = version
        ..author = author;
      await storage
          .setDocument(collectionSiteEventsPath(siteId), version.toString(), {
            docPayload: base64Encode(event.writeToBuffer()),
            docVersion: version,
            docTimeStamp: storage.serverTimestamp,
          });
    }
  }

  Future<void> open() async {
    appReplay = AppReplayBloc(siteId, storage: storage)
      ..add(CommonReplayBlocEvent(listen: true));
    siteReplay = SiteReplayBloc(siteId, storage: storage, useIsolates: false)
      ..add(CommonReplayBlocEvent(listen: true));
    optimistic = AppOptimisticBloc(
      siteId: siteId,
      appReplay: appReplay,
      siteReplay: siteReplay,
      allowedEmails: ValueCubit(
        AllowedEmailsBlocState(
          state: AllowedEmailsBlocState_State.success,
          emails: {me: AllowedEmailsBlocState_UserInfo(userId: myId)}.entries,
        )..freeze(),
      ),
      auth: ValueCubit(AuthBlocState(email: me)..freeze()),
      writer: _writer ?? StorageEventWriter(storage: storage),
    );
    await until(() => game?.status == GameStatus.playing);
  }

  TicTacToeGame? get game =>
      optimistic.state.hasEffective() ? optimistic.state.effective : null;

  Future<void> close() async {
    await optimistic.close();
    await appReplay.close();
    await siteReplay.close();
  }
}

SiteEvent app(AppEvent event) =>
    SiteEvent(appEvent: packAppEventWrapper(event.writeToBuffer()));

AppEvent move(int cell, int player) =>
    AppEvent(move: AppEvent_Move(x: cell % 3, y: cell ~/ 3, player: player));

Future<void> until(
  bool Function() condition, {
  Duration timeout = const Duration(seconds: 5),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (!condition()) {
    if (DateTime.now().isAfter(deadline)) {
      fail('condition not met within $timeout');
    }
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

void main() {
  setUpAll(() {
    HydratedBloc.storage = MemoryStorage();
    HyttaHubOptions.implementation = HyttaHubImplementation(
      storage: StorageEnum.memory,
      useIsolates: false,
      appBuildNumber: 80,
    );
  });

  test('a move shows at once, is written, and is confirmed', () async {
    final site = Site([]);
    await site.seed([
      (myId, SiteEvent(newSite: SiteEvent_NewSite())),
      (myId, SiteEvent(addMember: SiteEvent_AddMember())),
      (myId, app(AppEvent(startGame: AppEvent_StartGame()))),
    ]);
    await site.open();
    expect(site.game!.xPlayerId, myId);

    site.optimistic.submit(move(4, 1));
    await pumpEventQueue(times: 1);
    // Predicted before the round trip...
    expect(site.game!.board[4], 1);
    expect(site.game!.turn, 2);

    // ...then written as v4, signed by me, and confirmed by its echo.
    await until(
      () => site.optimistic.meta.status == SyncStatus.SYNC_STATUS_SYNCED,
    );
    expect(site.appReplay.state.game.board[4], 1);
    final doc = await storage.getDocument(
      collectionSiteEventsPath(site.siteId),
      '4',
    );
    final written = SiteEvent.fromBuffer(base64Decode(doc![docPayload]));
    expect(written.author, myId);
    expect(site.optimistic.meta.rollbackSeq, 0);

    // Out of turn now: rejected before anything is written.
    site.optimistic.submit(move(0, 1));
    await until(() => site.optimistic.meta.rejectedSeq == 1);
    expect(site.optimistic.meta.pending, isEmpty);

    await site.close();
  });

  test('vs bot: the bot answers through the same queue', () async {
    final site = Site([]);
    await site.seed([
      (myId, SiteEvent(newSite: SiteEvent_NewSite())),
      (myId, app(AppEvent(startGame: AppEvent_StartGame(vsBot: true)))),
    ]);
    await site.open();
    final bot = TicTacToeBot(
      appReplayBloc: site.appReplay,
      optimisticBloc: site.optimistic,
    )..start();

    site.optimistic.submit(move(4, 1));
    await until(() => site.appReplay.state.game.board.contains(2));

    final board = site.appReplay.state.game.board;
    expect(board.where((c) => c == 2), hasLength(1)); // exactly one reply
    expect(site.appReplay.state.game.turn, 1);
    await until(
      () => site.optimistic.meta.status == SyncStatus.SYNC_STATUS_SYNCED,
    );
    expect(site.game!.board, board);

    bot.stop();
    await site.close();
  });

  test('a failed write rolls the move back', () async {
    final site = Site([], writer: FailingWriter());
    await site.seed([
      (myId, SiteEvent(newSite: SiteEvent_NewSite())),
      (myId, SiteEvent(addMember: SiteEvent_AddMember())),
      (myId, app(AppEvent(startGame: AppEvent_StartGame()))),
    ]);
    await site.open();

    site.optimistic.submit(move(4, 1));
    await until(() => site.optimistic.meta.rollbackSeq == 1);
    expect(site.optimistic.meta.status, SyncStatus.SYNC_STATUS_ERROR);
    expect(site.game!.board[4], 0);
    expect(site.game!.turn, 1);

    await site.close();
  });
}
