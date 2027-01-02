// Copyright (c) 2025 bjorge

import 'dart:async';

import 'package:tictactoe/routers/app_routes.dart';
import 'package:tictactoe/routers/app_router.dart';
import 'package:tictactoe/firebase_options.dart';
import 'package:hyttahub/hyttahub.dart';
import 'package:hyttahub/proto/hyttahub_implementation.pb.dart';
import 'package:hyttahub/utilities/persistence_registries.dart';
import 'package:hyttahub_firebase/firebase_hyttahub_auth.dart';

import 'package:hyttahub_firebase/firestore_hyttahub_storage.dart';
import 'package:hyttahub_pocketbase/pocketbase_http_client.dart';
import 'package:hyttahub_pocketbase/pocketbase_hyttahub_auth.dart';

import 'package:hyttahub_pocketbase/pocketbase_hyttahub_storage.dart';
import 'package:tictactoe/proto/app_events.pb.dart';
import 'package:tictactoe/l10n/app_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:pocketbase/pocketbase.dart';
import 'package:flutter/foundation.dart';
import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:path_provider/path_provider.dart';

String appVersion = "2.0.5";
// 80: AppReplayBlocState moved its game fields into TicTacToeGame. Hydrated
// state is keyed by build number, so the bump discards the old layout and
// rebuilds it from the cached events.
int appBuildNumber = 80;


/// Returns the base URL for the local PocketBase emulator,
/// adapting to web, Android emulator, and native platforms.
String _pocketbaseEmulatorUrl() {
  if (kIsWeb) {
    final host = Uri.base.host.isNotEmpty ? Uri.base.host : 'localhost';
    return 'http://$host:8090';
  }
  if (!kIsWeb && Platform.isAndroid) return 'http://10.0.2.2:8090';
  return 'http://127.0.0.1:8090';
}

const String _cloudRootCollection = 'tictactoe';

void registerPersistence() {
  PersistenceRegistry.registerImplementation(HyttaHubImplementationDescriptor(
    id: 'firebase',
    name: 'Firebase Cloud',
    type: StorageEnum.cloud,
    storageBuilder: () => FirestoreHyttaHubStorage(),
    authBuilder: () => FirebaseHyttaHubAuth(),

  ));

  // PocketBase local emulator — connects to http://localhost:8090 (or the
  // Android emulator equivalent). Start the emulator with:
  //   cd tool/pocketbase_emulator
  //   docker run --rm -it -p 8090:8090 ... hyttahub-pocketbase-emulator
  final pb = PocketBase(_pocketbaseEmulatorUrl());
  PersistenceRegistry.registerImplementation(HyttaHubImplementationDescriptor(
    id: 'pocketbase',
    name: 'PocketBase (local)',
    type: StorageEnum.cloud,
    storageBuilder: () => PocketbaseHyttaHubStorage(client: pb),
    authBuilder: () => PocketbaseHyttaHubAuth(client: pb),

  ));

  // PocketBase OTP local emulator — single email-only OTP auth.
  // On web, uses HttpOnly pb_auth cookies via BrowserClient(withCredentials: true).
  // On non-web platforms, persists auth state in HydratedBloc.storage.
  const otpAuthStorageKey = 'pb_auth:$_cloudRootCollection:pocketbase_otp';
  final pbOtp = kIsWeb
      ? PocketBase(
          _pocketbaseEmulatorUrl(),
          httpClientFactory: createPocketbaseHttpClient,
        )
      : PocketBase(
          _pocketbaseEmulatorUrl(),
          authStore: AsyncAuthStore(
            initial: HydratedBloc.storage.read(otpAuthStorageKey) as String?,
            save: (data) => HydratedBloc.storage.write(otpAuthStorageKey, data),
            clear: () => HydratedBloc.storage.delete(otpAuthStorageKey),
          ),
        );
  PersistenceRegistry.registerImplementation(HyttaHubImplementationDescriptor(
    id: 'pocketbase_otp',
    name: 'PocketBase OTP (local)',
    type: StorageEnum.cloud,
    authMode: AuthModeEnum.otp,
    storageBuilder: () => PocketbaseHyttaHubStorage(client: pbOtp),
    authBuilder: () => PocketbaseHyttaHubAuth(
      client: pbOtp,
      useCookieAuth: kIsWeb,
      isPersistedSessionPresent: kIsWeb
          ? null
          : () => HydratedBloc.storage.read(otpAuthStorageKey) != null,
    ),
  ));

  PersistenceRegistry.registerImplementation(HyttaHubImplementationDescriptor(
    id: 'memory',
    name: 'In-Memory',
    type: StorageEnum.memory,
  ));

  PersistenceRegistry.registerImplementation(HyttaHubImplementationDescriptor(
    id: 'local',
    name: 'Local Storage',
    type: StorageEnum.local,
  ));

  PersistenceRegistry.onInitializePlatform = (storage) async {
    // Retrieve the saved implementationId to distinguish cloud backends.
    const cloudRootCollection = 'tictactoe';
    final savedPlatform = HydratedBloc.storage.read('PlatformCubit:persistence:$cloudRootCollection');
    final implementationId = savedPlatform != null
        ? savedPlatform['implementationId'] as String? ?? 'memory'
        : 'memory';

    if (storage == StorageEnum.cloud || implementationId == 'firebase') {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
        
        FirebaseFirestore.instance.settings = const Settings(persistenceEnabled: false);
        if (kDebugMode) {
          final host = kIsWeb ? 'localhost' : (Platform.isAndroid ? '10.0.2.2' : '127.0.0.1');
          FirebaseFirestore.instance.useFirestoreEmulator(host, 8080);
          await FirebaseAuth.instance.useAuthEmulator(host, 9099);
          FirebaseStorage.instance.useStorageEmulator(host, 9199);
          FirebaseFunctions.instance.useFunctionsEmulator(host, 5001);
        }
      }
    }
  };
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  HydratedBloc.storage = await HydratedStorage.build(
    storageDirectory:
        kIsWeb
            ? HydratedStorageDirectory.web
            : HydratedStorageDirectory((await getTemporaryDirectory()).path),
  );

  registerPersistence();

  const cloudRootCollection = _cloudRootCollection;
  final savedPlatform = HydratedBloc.storage.read('PlatformCubit:persistence:$cloudRootCollection');
  final implementationId = savedPlatform != null 
    ? savedPlatform['implementationId'] as String? ?? 'memory'
    : 'memory';
  
  final descriptor = PersistenceRegistry.getImplementation(implementationId);
  final storage = descriptor?.type ?? StorageEnum.memory;
  final authMode = descriptor?.authMode ?? AuthModeEnum.password;

  HyttaHubOptions.appTitle = "Tic-Tac-Toe";
  HyttaHubOptions.appVersion = appVersion;
  HyttaHubOptions.appBuildNumber = appBuildNumber;
  // Every replay bloc probes storage this often while idle and catches up
  // on events the realtime stream dropped. The optimistic bloc's pending
  // timeout derives from it (13 s + 2 s), as in alacarte.
  HyttaHubOptions.resyncInterval = const Duration(seconds: 13);

  HyttaHubOptions.appEventDescriptionBuilder = (context, siteEvent) {
    if (!siteEvent.hasAppEvent()) return AppLocalizations.of(context)?.app_appSpecificEvent ?? "App specific event";
    
    final appEvent = AppEvent.fromBuffer(siteEvent.appEvent.payload);
    final localizations = AppLocalizations.of(context);
    if (localizations == null) return "App specific event";

    if (appEvent.hasMove()) return localizations.app_eventMove(appEvent.move.player, appEvent.move.x, appEvent.move.y);
    if (appEvent.hasStartGame()) return localizations.app_eventStartGame(appEvent.startGame.vsBot.toString());
    if (appEvent.hasPlayAgain()) return localizations.app_eventPlayAgain;
    if (appEvent.hasClaimTimeoutWin()) {
      return localizations.app_eventClaimTimeoutWin(
        appEvent.claimTimeoutWin.waitedMs.toInt() ~/ 1000,
      );
    }
    
    return localizations.app_appSpecificEvent;
  };

  await PersistenceRegistry.initializePlatform(storage);

  await initializeHyttaHub(
    implementation: HyttaHubImplementation(
      storage: storage,
      implementationId: implementationId,
      authMode: authMode,
      appBuildNumber: appBuildNumber,
      appId: 'hyttahub.example.tictactoe',
      cloudRootCollection: cloudRootCollection,
      // turn off use of isolates for now in the web
      useIsolates: !kIsWeb,
    ),
    siteScreenRoute: (siteId) => SiteScreenRoute.fullPath(siteId),
  );



  runApp(const AppRouter());
}

