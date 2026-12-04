// Copyright (c) 2026 bjorge

import 'package:hyttahub/collection_paths.dart';
import 'package:hyttahub/hyttahub_options.dart';
import 'package:hyttahub/proto/common_blocs.pb.dart';
import 'package:hyttahub/proto/hyttahub_implementation.pb.dart';
import 'package:hyttahub/storage/base_hyttahub_storage.dart';
import 'package:hyttahub/storage/hyttahub_storage_factory.dart';
import 'package:hyttahub/storage/realtime_listener_service.dart';

/// Writes one already-encoded `SiteEvent` to a site's event log.
///
/// This is the normal-move branch of an app's `AppSubmitBloc`, without the
/// bloc: [BaseOptimisticBloc] allocates the version and author itself, so all
/// that is left is the write. One-shot flows (new game, play again) keep using
/// the app's submit bloc.
abstract class EventWriter {
  const EventWriter();

  /// Writes [encoded] (base64 `SiteEvent`) as [version]. Completes when
  /// storage acknowledges the write; throws on failure.
  Future<void> write({
    required String siteId,
    required int version,
    required String encoded,
  });

  /// Maps a failure thrown by [write] to an error code.
  CommonSubmitBlocState_ErrorCode errorCodeFor(Object error);

  /// The base64 `SiteEvent` stored at [version], or null if there is none.
  ///
  /// Read after a failed [write] to tell what actually happened, without
  /// relying on backend-specific errors: our own event means the write landed
  /// after all; another event means the version was taken (backends reject a
  /// write over an existing event); nothing means it genuinely failed.
  Future<String?> readVersion({required String siteId, required int version});

  /// The highest version of [siteId]'s event log this client knows exists,
  /// beyond what the replay blocs passed to the optimistic bloc show: another
  /// listener on the same log may be further along, or the wire may have
  /// carried a version no replay has taken yet. Folded into version
  /// allocation so a write does not collide with it. 0 when unknown.
  int highestKnownVersion({required String siteId}) => 0;

  /// Asks the realtime transport to reconnect after an echo never arrived.
  /// A no-op for backends whose listeners heal themselves.
  Future<void> reconnectRealtime();
}

/// [EventWriter] over a [BaseHyttaHubStorage].
class StorageEventWriter extends EventWriter {
  StorageEventWriter({BaseHyttaHubStorage? storage})
    : _storageOverride = storage;

  final BaseHyttaHubStorage? _storageOverride;

  BaseHyttaHubStorage get storage =>
      _storageOverride ??
      HyttaHubStorageFactory.getStorage(
        HyttaHubOptions.implementation?.storage ?? StorageEnum.cloud,
      );

  @override
  Future<void> write({
    required String siteId,
    required int version,
    required String encoded,
  }) {
    final s = storage;
    return s.setDocument(collectionSiteEventsPath(siteId), version.toString(), {
      docPayload: encoded,
      docVersion: version,
      docTimeStamp: s.serverTimestamp,
    });
  }

  @override
  Future<String?> readVersion({
    required String siteId,
    required int version,
  }) async {
    final doc = await storage.getDocument(
      collectionSiteEventsPath(siteId),
      version.toString(),
    );
    final payload = doc?[docPayload];
    return payload is String ? payload : null;
  }

  /// From the storage's [RealtimeListenerService]: the furthest any
  /// registrant on the site's log has got, or the wire has carried.
  @override
  int highestKnownVersion({required String siteId}) =>
      RealtimeListenerService.of(
        storage,
      ).highestKnownVersion(collectionSiteEventsPath(siteId)) ??
      0;

  @override
  CommonSubmitBlocState_ErrorCode errorCodeFor(Object error) =>
      storage.isPermissionDenied(error)
      ? CommonSubmitBlocState_ErrorCode.permissionDenied
      : CommonSubmitBlocState_ErrorCode.networkError;

  @override
  Future<void> reconnectRealtime() => storage.reconnectRealtime();
}
