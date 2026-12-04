import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:hyttahub/collection_paths.dart';
import 'package:hyttahub/proto/allowed_emails_bloc.pb.dart';
import 'package:hyttahub/hyttahub_options.dart';
import 'package:hyttahub/storage/hyttahub_storage_factory.dart';
import 'package:hyttahub/storage/realtime_listener_service.dart';
import 'package:hyttahub/proto/hyttahub_implementation.pb.dart';

class AllowedEmailsBloc
    extends Bloc<AllowedEmailsBlocEvent, AllowedEmailsBlocState> {
  AllowedEmailsBloc(this.collectionPath) : super(AllowedEmailsBlocState()) {
    on<AllowedEmailsBlocEvent>(_onAllowedEmailsBlocEvent);
  }

  final String collectionPath;

  FutureOr<void> _onAllowedEmailsBlocEvent(
    AllowedEmailsBlocEvent event,
    Emitter<AllowedEmailsBlocState> emit,
  ) async {
    if (event.hasFetchNow()) {
      emit(
        AllowedEmailsBlocState(state: AllowedEmailsBlocState_State.fetching)
          ..freeze(),
      );

      final storage = HyttaHubStorageFactory.getStorage(
        HyttaHubOptions.implementation?.storage ?? StorageEnum.cloud,
      );

      await emit.onEach<Map<String, Map<String, dynamic>>>(
        RealtimeListenerService.of(storage).watchCollection(collectionPath),
        onData: (collection) {
          final Map<String, AllowedEmailsBlocState_UserInfo> emails = {};
          for (final entry in collection.entries) {
            final data = entry.value;
            if (data.containsKey(docUserId)) {
              emails[entry.key] = AllowedEmailsBlocState_UserInfo(
                userId: data[docUserId] as int,
              );
            }
          }
          emit(
            AllowedEmailsBlocState(
              state: AllowedEmailsBlocState_State.success,
              emails: emails.entries,
            ),
          );
        },
        onError: (error, stackTrace) {
          // Note: In a real app we might want to check the error type
          // but our abstraction currently doesn't return FirebaseException.
          emit(
            AllowedEmailsBlocState(state: AllowedEmailsBlocState_State.error),
          );
        },
      );
    }
    if (event.hasUpdateNow()) {
      emit(event.updateNow);
    }
  }
}

class ServiceAllowedEmailsBloc extends AllowedEmailsBloc {
  ServiceAllowedEmailsBloc(super.collectionPath);
}

class SiteAllowedEmailsBloc extends AllowedEmailsBloc {
  SiteAllowedEmailsBloc(super.collectionPath);
}
