// Copyright (c) 2025 bjorge

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hyttahub/common_blocs/base_replay_bloc.dart';
import 'package:hyttahub/collection_paths.dart';
import 'package:hyttahub/hyttahub_options.dart';
import 'package:hyttahub/proto/common_blocs.pb.dart';
import 'package:hyttahub/proto/hyttahub_implementation.pb.dart';
import 'package:hyttahub/storage/in_memory_hyttahub_storage.dart';
import 'package:hyttahub/proto/service_replay_bloc.pb.dart';
import 'package:hyttahub/service_blocs/service_replay.dart';
import 'package:hyttahub/storage/hyttahub_storage_factory.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

class MockStorage implements Storage {
  final Map<String, dynamic> _data = <String, dynamic>{};

  @override
  dynamic read(String key) => _data[key];

  @override
  Future<void> write(String key, dynamic value) async => _data[key] = value;

  @override
  Future<void> delete(String key) async => _data.remove(key);

  @override
  Future<void> clear() async => _data.clear();

  @override
  Future<void> close() {
    return Future.value();
  }
}

// Top-level isolate handler for tests. Compatible with BaseReplayBloc's
// `replayIsolateHandler` — decodes protobuf state bytes, applies events,
// and returns base64-encoded protobuf bytes of the new state.
FutureOr<String> testReplayIsolateHandler(Map<String, dynamic> payload) {
  final String stateB64 = payload['state_proto_base64'] as String;
  final dynamic eventsDynamic = payload['events'];

  final Map<int, String> eventsMap = <int, String>{};
  if (eventsDynamic is Map) {
    eventsDynamic.forEach((k, v) {
      final int key = int.tryParse(k.toString()) ?? (k is int ? k : 0);
      eventsMap[key] = v as String;
    });
  }

  final List<int> stateBytes = base64Decode(stateB64);
  final ServiceReplayBlocState state = ServiceReplayBlocState.fromBuffer(
    stateBytes,
  );

  // For tests we simply merge the events into the state's events map.
  final ServiceReplayBlocState newState = state.deepCopy();
  newState.events.addAll(eventsMap);

  return base64Encode(newState.writeToBuffer());
}

// Top-level isolate handler for service replay. Runs in a background isolate
// via `compute()` and must be a top-level function.
FutureOr<Uint8List> serviceReplayIsolateHandler(Map<String, dynamic> payload) {
  final Uint8List serializedState = payload['serialized_state'] as Uint8List;
  final Map<int, String> eventsMap = payload['events'];

  final ServiceReplayBlocState state = ServiceReplayBlocState.fromBuffer(
    serializedState,
  );

  final ServiceReplayBlocState newState = serviceReplay(state, eventsMap);

  return newState.writeToBuffer();
}

// Top-level isolate handler for constructing initial state from hydrated events.
FutureOr<Uint8List> serviceHydrateIsolateHandler(Map<int, String> eventsMap) {
  // print('[test] serviceHydrateIsolateHandler eventsMap: $eventsMap');

  final ServiceReplayBlocState newState = serviceReplay(
    ServiceReplayBlocState(),
    eventsMap,
  );

  return newState.writeToBuffer();
}

// Simpler hydrate handler for tests that does not assume events are base64
// encoded protobufs - useful when events are simple string placeholders.
FutureOr<Uint8List> testHydrateIsolateHandler(Map<int, String> eventsMap) {
  final ServiceReplayBlocState newState = ServiceReplayBlocState();
  newState.events.addAll(eventsMap);
  return newState.writeToBuffer();
}

// A concrete implementation of BaseReplayBloc for testing purposes
class TestReplayBloc extends BaseReplayBloc<ServiceReplayBlocState> {
  TestReplayBloc(
    this.collectionPath, {
    this.validationResult = true,
    FutureOr<Uint8List> Function(Map<String, dynamic>)?
    replayIsolateHandlerOverride,
    FutureOr<Uint8List> Function(Map<int, String>)?
    hydrateIsolateHandlerOverride,
    this.handleEmptySnapshotCompleter,
    super.storage,
    Duration? gapTimeout = const Duration(milliseconds: 100),
    super.resyncInterval,
    super.useIsolates,
  }) : super(
         ServiceReplayBlocState(),
         gapTimeout: gapTimeout,
         replayIsolateHandler:
             replayIsolateHandlerOverride ?? serviceReplayIsolateHandler,
         hydrateIsolateHandler:
             hydrateIsolateHandlerOverride ?? serviceHydrateIsolateHandler,
       );

  @override
  StorageEnum get storageType => StorageEnum.cloud;

  final String collectionPath;
  final bool validationResult;
  final Completer? handleEmptySnapshotCompleter;

  @override
  String get collectionName => collectionPath;

  @override
  Future<String?> getCollectionPath() async => collectionPath;

  @override
  ServiceReplayBlocState replayEvents(
    ServiceReplayBlocState currentState,
    Map<int, String> newEventsData,
  ) {
    final newState = currentState.deepCopy();
    newState.events.addAll(newEventsData);
    return newState;
  }

  @override
  ServiceReplayBlocState stateCopyWithStatus(
    ServiceReplayBlocState currentState,
    CommonReplayStateEnum newStatusEnum,
  ) {
    return currentState.deepCopy()..state = newStatusEnum;
  }

  @override
  Map<int, String> stateGetEventsMap(ServiceReplayBlocState state) =>
      state.events;

  @override
  ServiceReplayBlocState fromBuffer(Uint8List bytes) {
    return ServiceReplayBlocState.fromBuffer(bytes);
  }

  @override
  Uint8List toBuffer(ServiceReplayBlocState state) {
    return state.writeToBuffer();
  }
}

void main() {
  group('BaseReplayBloc', () {
    late InMemoryHyttaHubStorage inMemoryStorage;
    const collectionPath = 'test_collection';

    setUp(() {
      HyttaHubStorageFactory.clear();
      HydratedBloc.storage = MockStorage();
      inMemoryStorage = InMemoryHyttaHubStorage();
      
      HyttaHubStorageFactory.setStorage(
        StorageEnum.memory,
        inMemoryStorage,
      );
    });

    TestReplayBloc buildBloc({
      bool validationResult = true,
      Completer? emptySnapshotCompleter,
      FutureOr<Uint8List> Function(Map<int, String>)?
      hydrateIsolateHandlerOverride,
      FutureOr<Uint8List> Function(Map<String, dynamic>)?
      replayIsolateHandlerOverride,
      Duration? gapTimeout = const Duration(milliseconds: 100),
      Duration? resyncInterval,
    }) {
      return TestReplayBloc(
        collectionPath,
        hydrateIsolateHandlerOverride: hydrateIsolateHandlerOverride,
        replayIsolateHandlerOverride: replayIsolateHandlerOverride,
        gapTimeout: gapTimeout,
        resyncInterval: resyncInterval,
        storage: HyttaHubStorageFactory.getStorage(
          StorageEnum.memory,
        ),
      );
    }

    test('initial state is correct', () {
      final bloc = buildBloc();
      expect(bloc.state, ServiceReplayBlocState());
      expect(bloc.state.state, CommonReplayStateEnum.hydrating);
    });

    group('Listen Event', () {
      blocTest<TestReplayBloc, ServiceReplayBlocState>(
        'emits ok with combined events when fetching initial data',
        setUp: () async {
          await inMemoryStorage.setDocument(collectionPath, '1', {
            docVersion: 1,
            docPayload: 'event1',
          });
          await inMemoryStorage.setDocument(collectionPath, '2', {
            docVersion: 2,
            docPayload: 'event2',
          });
        },
        build: buildBloc,
        act: (bloc) => bloc.add(CommonReplayBlocEvent(listen: true)),
        // The bloc emits an initial listening state with empty events,
        // then processes all initial events in a batch.
        wait: const Duration(milliseconds: 500),
        expect: () => [
          isA<ServiceReplayBlocState>()
              .having((s) => s.state, 'state', CommonReplayStateEnum.listening)
              .having((s) => s.events, 'events', {}),
          isA<ServiceReplayBlocState>()
              .having((s) => s.state, 'state', CommonReplayStateEnum.listening)
              .having((s) => s.events, 'events', {1: 'event1', 2: 'event2'}),
        ],
      );

      blocTest<TestReplayBloc, ServiceReplayBlocState>(
        'emits [uninitialized] on empty initial snapshot (new ordering)',
        build: buildBloc,
        act: (bloc) => bloc.add(CommonReplayBlocEvent(listen: true)),
        wait: const Duration(milliseconds: 500),
        expect: () => [
          isA<ServiceReplayBlocState>().having(
            (s) => s.state,
            'state',
            CommonReplayStateEnum.uninitializedListening,
          ),
        ],
      );

      blocTest<TestReplayBloc, ServiceReplayBlocState>(
        'correctly processes new events after initial fetch',
        setUp: () async {
          await inMemoryStorage.setDocument(collectionPath, '1', {
            docVersion: 1,
            docPayload: 'event1',
          });
        },
        build: buildBloc,
        act: (bloc) async {
          bloc.add(CommonReplayBlocEvent(listen: true));
          // Allow Firebase listener to initialize and apply the first event
          await Future.delayed(const Duration(milliseconds: 150));
          await inMemoryStorage.setDocument(collectionPath, '2', {
            docVersion: 2,
            docPayload: 'event2',
          });
        },
        wait: const Duration(milliseconds: 500),
        // The listener emits an initial listening state with empty events,
        // then a state with event1 (processed as a batch), then event2 added.
        expect: () => [
          isA<ServiceReplayBlocState>()
              .having((s) => s.state, 'state', CommonReplayStateEnum.listening)
              .having((s) => s.events, 'events', {}),
          isA<ServiceReplayBlocState>()
              .having((s) => s.state, 'state', CommonReplayStateEnum.listening)
              .having((s) => s.events, 'events', {1: 'event1'}),
          isA<ServiceReplayBlocState>()
              .having((s) => s.state, 'state', CommonReplayStateEnum.listening)
              .having((s) => s.events, 'events', {1: 'event1', 2: 'event2'}),
        ],
      );

      blocTest<TestReplayBloc, ServiceReplayBlocState>(
        'stops listening and clears state when listen is set to false',
        setUp: () async {
          await inMemoryStorage.setDocument(collectionPath, '1', {
            docVersion: 1,
            docPayload: 'event1',
          });
        },
        build: buildBloc,
        act: (bloc) async {
          // Start listening
          bloc.add(CommonReplayBlocEvent(listen: true));
          await Future.delayed(const Duration(milliseconds: 150));
          // Stop listening
          bloc.add(CommonReplayBlocEvent(listen: false));
        },
        wait: const Duration(milliseconds: 500),
        // Should emit listening with empty, then with event1, then hydrating with empty
        expect: () => [
          isA<ServiceReplayBlocState>()
              .having((s) => s.state, 'state', CommonReplayStateEnum.listening)
              .having((s) => s.events, 'events', {}),
          isA<ServiceReplayBlocState>()
              .having((s) => s.state, 'state', CommonReplayStateEnum.listening)
              .having((s) => s.events, 'events', {1: 'event1'}),
          isA<ServiceReplayBlocState>()
              .having((s) => s.state, 'state', CommonReplayStateEnum.hydrating)
              .having((s) => s.events, 'events', {}),
        ],
      );

      blocTest<TestReplayBloc, ServiceReplayBlocState>(
        'ignores events with version <= lastVersion (deduplication)',
        build: buildBloc,
        act: (bloc) async {
          // First, add events 1 and 2 normally to set _lastVersion to 2
          bloc.add(
            CommonReplayBlocEvent(
              newEvents: CommonReplayBlocEvent_NewEvents(
                events: {1: 'event1', 2: 'event2'}.entries,
              ),
            ),
          );
          // Wait for the first batch to be processed and _lastVersion updated
          await Future.delayed(const Duration(milliseconds: 50));

          // Then try to add events with old versions plus a new one
          // Events 1 and 2 should be filtered by _lastVersion check
          bloc.add(
            CommonReplayBlocEvent(
              newEvents: CommonReplayBlocEvent_NewEvents(
                events: {
                  1: 'duplicate_event1', // Should be ignored
                  2: 'duplicate_event2', // Should be ignored
                  3: 'new_event3', // Should be added
                }.entries,
              ),
            ),
          );
        },
        wait: const Duration(milliseconds: 150),
        // First emission has events 1 and 2, second adds only event 3
        expect: () => [
          isA<ServiceReplayBlocState>().having((s) => s.events, 'events', {
            1: 'event1',
            2: 'event2',
          }),
          isA<ServiceReplayBlocState>().having((s) => s.events, 'events', {
            1: 'event1',
            2: 'event2',
            3: 'new_event3',
          }),
        ],
      );

      blocTest<TestReplayBloc, ServiceReplayBlocState>(
        'buffers out-of-order events and replays sequentially when gap is filled',
        build: buildBloc,
        act: (bloc) async {
          // Send version 1 and 3 (gap at 2)
          bloc.add(
            CommonReplayBlocEvent(
              newEvents: CommonReplayBlocEvent_NewEvents(
                events: {1: 'event1', 3: 'event3'}.entries,
              ),
            ),
          );
          await Future.delayed(const Duration(milliseconds: 100));

          // Now fill the gap with version 2
          bloc.add(
            CommonReplayBlocEvent(
              newEvents: CommonReplayBlocEvent_NewEvents(events: {2: 'event2'}.entries),
            ),
          );
        },
        wait: const Duration(milliseconds: 200),
        // 1. Initial process of version 1.
        // 2. Processing of version 2 and 3 after gap is filled.
        expect: () => [
          isA<ServiceReplayBlocState>().having((s) => s.events, 'events', {
            1: 'event1',
          }),
          isA<ServiceReplayBlocState>().having((s) => s.events, 'events', {
            1: 'event1',
            2: 'event2',
            3: 'event3',
          }),
        ],
      );

      blocTest<TestReplayBloc, ServiceReplayBlocState>(
        'skips missing events after gap timeout',
        build: () => buildBloc(gapTimeout: const Duration(milliseconds: 10)),
        act: (bloc) async {
          // Send version 1 and 3 (gap at 2)
          bloc.add(
            CommonReplayBlocEvent(
              newEvents: CommonReplayBlocEvent_NewEvents(
                events: {1: 'event1', 3: 'event3'}.entries,
              ),
            ),
          );
        },
        // Gap timeout is configured to 10ms above. Wait for it.
        wait: const Duration(seconds: 1),
        expect: () => [
          isA<ServiceReplayBlocState>().having((s) => s.events, 'events', {
            1: 'event1',
          }),
          // After timeout, version 3 should be replayed (skipping 2)
          isA<ServiceReplayBlocState>().having((s) => s.events, 'events', {
            1: 'event1',
            3: 'event3',
          }),
        ],
      );

      blocTest<TestReplayBloc, ServiceReplayBlocState>(
        'fills the gap from storage instead of skipping it',
        build: () => buildBloc(gapTimeout: const Duration(milliseconds: 10)),
        act: (bloc) async {
          // v2 exists in storage but was never delivered by the realtime
          // stream — the case that previously replayed state without it.
          await inMemoryStorage.setDocument(collectionPath, '2', {
            docVersion: 2,
            docPayload: 'event2',
          });
          bloc.add(
            CommonReplayBlocEvent(
              newEvents: CommonReplayBlocEvent_NewEvents(
                events: {1: 'event1', 3: 'event3'}.entries,
              ),
            ),
          );
        },
        wait: const Duration(seconds: 1),
        expect: () => [
          isA<ServiceReplayBlocState>().having((s) => s.events, 'events', {
            1: 'event1',
          }),
          // v2 is recovered from storage, so v3 is replayed after it rather
          // than the gap being skipped.
          isA<ServiceReplayBlocState>().having((s) => s.events, 'events', {
            1: 'event1',
            2: 'event2',
            3: 'event3',
          }),
        ],
      );

      test('gapTimeout defaults to one resync interval plus slack', () {
        final previousGlobal = HyttaHubOptions.resyncInterval;
        HyttaHubOptions.resyncInterval = null;
        try {
          // A gap timeout shorter than the resync interval pre-empts its own
          // recovery, so the default has to clear the interval.
          final derived = buildBloc(
            gapTimeout: null,
            resyncInterval: const Duration(seconds: 12),
          );
          expect(derived.gapTimeout, greaterThan(const Duration(seconds: 12)));

          // The globally configured interval is honoured too.
          HyttaHubOptions.resyncInterval = const Duration(seconds: 12);
          final fromGlobal = buildBloc(gapTimeout: null);
          expect(
            fromGlobal.gapTimeout,
            greaterThan(const Duration(seconds: 12)),
          );
          HyttaHubOptions.resyncInterval = null;

          // An explicit value still wins.
          final explicit = buildBloc(gapTimeout: const Duration(seconds: 3));
          expect(explicit.gapTimeout, const Duration(seconds: 3));

          // With no resync configured there is nothing to wait for.
          final noResync = buildBloc(gapTimeout: null);
          expect(noResync.gapTimeout, const Duration(seconds: 5));

          derived.close();
          fromGlobal.close();
          explicit.close();
          noResync.close();
        } finally {
          HyttaHubOptions.resyncInterval = previousGlobal;
        }
      });

      blocTest<TestReplayBloc, ServiceReplayBlocState>(
        'clears local state and refetches when validation fails',
        build: () => buildBloc(validationResult: false),
        seed: () => ServiceReplayBlocState(events: {1: 'stale_event'}.entries),
        act: (bloc) {
          // Add some data to firestore that should be fetched after clearing
          inMemoryStorage.setDocument(collectionPath, '2', {
            docVersion: 2,
            docPayload: 'fresh_event',
          });
          bloc.add(CommonReplayBlocEvent(listen: true));
        },
        wait: const Duration(seconds: 1),
        expect: () => [
          isA<ServiceReplayBlocState>().having(
            (s) => s.state,
            'state',
            CommonReplayStateEnum.uninitializedListening,
          ),
          isA<ServiceReplayBlocState>()
              .having((s) => s.state, 'state', CommonReplayStateEnum.listening)
              .having((s) => s.events, 'events', {2: 'fresh_event'}),
        ],
      );
    });

    group('NewEvents Event', () {
      blocTest<TestReplayBloc, ServiceReplayBlocState>(
        'correctly replays new events onto the current state',
        build: buildBloc,
        act: (bloc) async {
          // Manually initialize by adding event 1
          bloc.add(
            CommonReplayBlocEvent(
              newEvents: CommonReplayBlocEvent_NewEvents(events: {1: 'event1'}.entries),
            ),
          );
          await Future.delayed(const Duration(milliseconds: 50));

          bloc.add(
            CommonReplayBlocEvent(
              newEvents: CommonReplayBlocEvent_NewEvents(
                events: {2: 'event2', 3: 'event3'}.entries,
              ),
            ),
          );
        },
        wait: const Duration(milliseconds: 500),
        expect: () => [
          isA<ServiceReplayBlocState>().having((s) => s.events, 'events', {
            1: 'event1',
          }),
          isA<ServiceReplayBlocState>().having((s) => s.events, 'events', {
            1: 'event1',
            2: 'event2',
            3: 'event3',
          }),
        ],
      );
    });

    group('Hydration', () {
      test('full hydration flow: serialize → deserialize → listen', () async {
        // Create a bloc with some events and serialize it
        final bloc1 = buildBloc(
          hydrateIsolateHandlerOverride: testHydrateIsolateHandler,
        );

        // Add some events to in-memory storage
        await inMemoryStorage.setDocument(collectionPath, '1', {
          docVersion: 1,
          docPayload: 'event1',
        });
        await inMemoryStorage.setDocument(collectionPath, '2', {
          docVersion: 2,
          docPayload: 'event2',
        });

        // Listen and let it load events
        bloc1.add(CommonReplayBlocEvent(listen: true));
        await Future.delayed(const Duration(milliseconds: 200));

        // Verify events were loaded
        expect(bloc1.state.events, {1: 'event1', 2: 'event2'});

        // Serialize the state
        final json = bloc1.toJson(bloc1.state);
        expect(json, isNotNull);

        // Close the first bloc
        await bloc1.close();

        // Create a new bloc and restore from JSON
        final bloc2 = buildBloc(
          hydrateIsolateHandlerOverride: testHydrateIsolateHandler,
        );
        final restoredState = bloc2.fromJson(json!);
        expect(restoredState?.state, CommonReplayStateEnum.hydrating);

        // Now listen - should restore the hydrated events
        bloc2.add(CommonReplayBlocEvent(listen: true));
        await Future.delayed(const Duration(milliseconds: 200));

        // Verify the events were restored from hydration
        expect(bloc2.state.events, {1: 'event1', 2: 'event2'});
        expect(bloc2.state.state, CommonReplayStateEnum.listening);

        await bloc2.close();
      });

      test('toJson and fromJson work correctly', () async {
        final bloc = buildBloc(
          hydrateIsolateHandlerOverride: testHydrateIsolateHandler,
        );
        // `state` not used here; we'll construct the serializable state below

        // build a state that uses simple string events since we're using
        // testHydrateIsolateHandler which doesn't decode base64.
        final json = bloc.toJson(
          ServiceReplayBlocState(events: {1: 'test_event'}.entries),
        );
        final restoringState = bloc.fromJson(json!);
        expect(restoringState?.state, CommonReplayStateEnum.hydrating);
        // The fromJson stores events in _hydratedEvents and returns a copy of
        // the current state (which is the initial empty state). The actual
        // hydration happens later when listen is triggered.
        expect(restoringState?.events, isEmpty);
      });

      test('fromJson returns null on error', () {
        final bloc = buildBloc(
          hydrateIsolateHandlerOverride: testHydrateIsolateHandler,
        );
        final json = {'events_map': 'invalid data'};
        final newState = bloc.fromJson(json);
        expect(newState, isNull);
      });

      test('toJson handles empty events map', () async {
        final bloc = buildBloc(
          hydrateIsolateHandlerOverride: testHydrateIsolateHandler,
        );
        final state = ServiceReplayBlocState(); // Empty events map
        final json = bloc.toJson(state);
        final restoringState = bloc.fromJson(json!);
        expect(restoringState?.state, CommonReplayStateEnum.hydrating);

        await Future.delayed(const Duration(milliseconds: 100));
        expect(bloc.state.events, isEmpty);
      });
    });

    group('Replay ordering', () {
      // A replay held mid-flight (as a slow isolate replay would be) must not
      // let later deliveries strand events or overwrite a reset. Handlers
      // used to run concurrently: a batch arriving during a replay found its
      // predecessor already taken from the buffer, armed the gap timer, and
      // then sat there until it fired, though nothing was missing.
      late _HeldReplay held;

      TestReplayBloc buildHeldBloc() => TestReplayBloc(
            collectionPath,
            storage: inMemoryStorage,
            // Long enough that only a stall could wait for it.
            gapTimeout: const Duration(seconds: 30),
            replayIsolateHandlerOverride: held.call,
            // A held replay captures a Completer, which cannot cross an
            // isolate boundary.
            useIsolates: false,
          );

      CommonReplayBlocEvent newEvents(Map<int, String> events) =>
          CommonReplayBlocEvent(
            newEvents: CommonReplayBlocEvent_NewEvents(events: events.entries),
          );

      setUp(() => held = _HeldReplay());

      test('a batch arriving during a replay is not stranded', () async {
        final bloc = buildHeldBloc();

        bloc.add(newEvents({1: 'event1'}));
        await held.firstStarted;
        bloc.add(newEvents({2: 'event2'}));
        await pumpEventQueue();
        held.release();
        await pumpEventQueue();

        expect(bloc.state.events, {1: 'event1', 2: 'event2'});
        await bloc.close();
      });

      test('out-of-order batches during a replay drain in one pass', () async {
        final bloc = buildHeldBloc();

        bloc.add(newEvents({1: 'event1'}));
        await held.firstStarted;
        bloc.add(newEvents({3: 'event3'}));
        bloc.add(newEvents({2: 'event2'}));
        await pumpEventQueue();
        held.release();
        await pumpEventQueue();

        expect(bloc.state.events, {1: 'event1', 2: 'event2', 3: 'event3'});
        await bloc.close();
      });

      test('listen: false during a replay is not overwritten by it', () async {
        final bloc = buildHeldBloc();

        bloc.add(newEvents({1: 'event1'}));
        await held.firstStarted;
        bloc.add(CommonReplayBlocEvent(listen: false));
        await pumpEventQueue();
        held.release();
        await pumpEventQueue();

        expect(bloc.state.state, CommonReplayStateEnum.hydrating);
        expect(bloc.state.events, isEmpty);
        await bloc.close();
      });
    });

    group('Resync Interval', () {
      test('auto-resync polls highest version and fetches missing events', () async {
        await inMemoryStorage.setDocument(
          collectionPath,
          '1',
          {docVersion: 1, docPayload: 'event1'},
        );

        final bloc = buildBloc(
          resyncInterval: const Duration(milliseconds: 100),
          hydrateIsolateHandlerOverride: testHydrateIsolateHandler,
        );

        bloc.add(CommonReplayBlocEvent(listen: true));
        await Future.delayed(const Duration(milliseconds: 100));
        expect(bloc.state.events, {1: 'event1'});

        // Add event 2 directly to storage bypassing real-time listener
        await inMemoryStorage.setDocument(
          collectionPath,
          '2',
          {docVersion: 2, docPayload: 'event2'},
        );

        // Wait for resync interval timer to fire
        await Future.delayed(const Duration(milliseconds: 250));

        expect(bloc.state.events, {1: 'event1', 2: 'event2'});
        await bloc.close();
      });

      test('two blocs on one log share one storage stream', () async {
        // SiteReplayBloc and an app replay bloc both follow site_events: one
        // realtime subscription, fanned out by RealtimeListenerService.
        final spy = _ReconnectSpyStorage();
        await spy.setDocument(
          collectionPath,
          '1',
          {docVersion: 1, docPayload: 'event1'},
        );

        final first = TestReplayBloc(
          collectionPath,
          storage: spy,
          hydrateIsolateHandlerOverride: testHydrateIsolateHandler,
        )..add(CommonReplayBlocEvent(listen: true));
        await Future.delayed(const Duration(milliseconds: 50));
        final second = TestReplayBloc(
          collectionPath,
          storage: spy,
          hydrateIsolateHandlerOverride: testHydrateIsolateHandler,
        )..add(CommonReplayBlocEvent(listen: true));
        await Future.delayed(const Duration(milliseconds: 50));

        expect(spy.listenEventsCount, 1);
        // The second joined late and was seeded on its own.
        expect(second.state.events, {1: 'event1'});

        await spy.setDocument(
          collectionPath,
          '2',
          {docVersion: 2, docPayload: 'event2'},
        );
        await Future.delayed(const Duration(milliseconds: 50));
        expect(first.state.events, {1: 'event1', 2: 'event2'});
        expect(second.state.events, {1: 'event1', 2: 'event2'});

        // Closing one leaves the other listening on the same stream.
        await first.close();
        await spy.setDocument(
          collectionPath,
          '3',
          {docVersion: 3, docPayload: 'event3'},
        );
        await Future.delayed(const Duration(milliseconds: 50));
        expect(second.state.events.keys, [1, 2, 3]);
        expect(spy.listenEventsCount, 1);

        await second.close();
      });

      test('auto-resync asks storage to reconnect instead of re-listening',
          () async {
        // Events in storage that never arrived are the evidence the realtime
        // stream is stale, so the bloc says what it wants. It used to cancel
        // and re-listen, leaving the storage layer to infer the intent from
        // the timing of the cancel.
        final spy = _ReconnectSpyStorage();
        await spy.setDocument(
          collectionPath,
          '1',
          {docVersion: 1, docPayload: 'event1'},
        );

        final bloc = TestReplayBloc(
          collectionPath,
          storage: spy,
          resyncInterval: const Duration(milliseconds: 100),
          hydrateIsolateHandlerOverride: testHydrateIsolateHandler,
        );

        bloc.add(CommonReplayBlocEvent(listen: true));
        await Future.delayed(const Duration(milliseconds: 100));
        expect(spy.reconnectCount, 0, reason: 'nothing missing yet');

        final listensBefore = spy.listenEventsCount;

        // Slip an event into storage without notifying the listener. It
        // was written a while ago, so it was missed rather than in flight.
        spy.data.putIfAbsent(collectionPath, () => {})['2'] = {
          docVersion: 2,
          docPayload: 'event2',
          docTimeStamp: DateTime.now()
              .subtract(const Duration(seconds: 30))
              .toIso8601String(),
        };
        await Future.delayed(const Duration(milliseconds: 250));

        expect(bloc.state.events, {1: 'event1', 2: 'event2'});
        expect(spy.reconnectCount, greaterThan(0),
            reason: 'the resync should have asked for a fresh transport');
        expect(spy.listenEventsCount, listensBefore,
            reason: 'and should not have re-listened to do it');

        await bloc.close();
      });
    });
  });
}

/// A replay handler whose first call blocks until [release], standing in for
/// a slow isolate replay. Later calls run straight through.
class _HeldReplay {
  final Completer<void> _gate = Completer<void>();
  final Completer<void> _started = Completer<void>();

  /// Completes once the first replay is in flight and holding.
  Future<void> get firstStarted => _started.future;

  void release() => _gate.complete();

  Future<Uint8List> call(Map<String, dynamic> payload) async {
    if (!_started.isCompleted) {
      _started.complete();
      await _gate.future;
    }
    final state = ServiceReplayBlocState.fromBuffer(
      payload['serialized_state'] as Uint8List,
    );
    final events = payload['events'] as Map<int, String>;
    return (state.deepCopy()..events.addAll(events)).writeToBuffer();
  }
}

/// Counts the calls the resync path depends on, over real in-memory storage.
class _ReconnectSpyStorage extends InMemoryHyttaHubStorage {
  int reconnectCount = 0;
  int listenEventsCount = 0;

  /// Probed like PocketBase, so the healthcheck runs.
  @override
  bool get needsLivenessProbe => true;

  @override
  Future<void> reconnectRealtime() async {
    reconnectCount++;
    await super.reconnectRealtime();
  }

  @override
  Stream<Map<int, String>> listenEvents(
    String path, {
    required int Function() lastVersion,
    required String versionField,
    required String payloadField,
  }) {
    listenEventsCount++;
    return super.listenEvents(
      path,
      lastVersion: lastVersion,
      versionField: versionField,
      payloadField: payloadField,
    );
  }
}
