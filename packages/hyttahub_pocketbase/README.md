# hyttahub_pocketbase

PocketBase persistence implementations for the `hyttahub` package.

## Features

Provides PocketBase-specific implementations for:
*   Authentication (`PocketbaseHyttaHubAuth`)
*   Storage (`PocketbaseHyttaHubStorage`)

## Usage

To use this package, create a `PocketBase` client and register the PocketBase persistence implementation with the `hyttahub` `PersistenceRegistry` before calling `initializeHyttaHub()`.

### Email + Password Authentication

```dart
import 'package:flutter/material.dart';
import 'package:pocketbase/pocketbase.dart';
import 'package:hyttahub/hyttahub.dart';
import 'package:hyttahub/proto/hyttahub_implementation.pb.dart';
import 'package:hyttahub/utilities/persistence_registries.dart';

import 'package:hyttahub_pocketbase/pocketbase_hyttahub_auth.dart';
import 'package:hyttahub_pocketbase/pocketbase_hyttahub_storage.dart';

void registerPersistence() {
  final pb = PocketBase('https://your-pocketbase-host.example.com');

  PersistenceRegistry.registerImplementation(
    HyttaHubImplementationDescriptor(
      id: 'pocketbase',
      name: 'PocketBase',
      type: StorageEnum.cloud,
      storageBuilder: () => PocketbaseHyttaHubStorage(client: pb),
      authBuilder: () => PocketbaseHyttaHubAuth(client: pb),
    ),
  );
}
```

### One-Time Password (OTP) Authentication

Set `authMode: AuthModeEnum.otp` on both `HyttaHubImplementationDescriptor` and `HyttaHubImplementation`.

- **Web (`kIsWeb`)**: Pass `httpClientFactory: createPocketbaseHttpClient` (which sets `BrowserClient.withCredentials = true`) and `useCookieAuth: true` on `PocketbaseHyttaHubAuth`. The PocketBase server sets a first-party `HttpOnly` `pb_auth` cookie so sessions survive browser script-storage eviction (such as Safari ITP's 7-day `IndexedDB`/`localStorage` purge). For Safari first-party cookie persistence in production, serve the Flutter web app and PocketBase from the same origin (e.g., `pb_public/` or a reverse proxy) or sibling subdomains sharing a root domain with `AUTH_COOKIE_DOMAIN`.
- **Native (iOS / Android / Desktop)**: Pass PocketBase's `AsyncAuthStore` backed by `HydratedBloc.storage` to persist the auth token across app restarts.

```dart
import 'package:flutter/foundation.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:pocketbase/pocketbase.dart';
import 'package:hyttahub/proto/hyttahub_implementation.pb.dart';
import 'package:hyttahub/utilities/persistence_registries.dart';
import 'package:hyttahub_pocketbase/pocketbase_http_client.dart';
import 'package:hyttahub_pocketbase/pocketbase_hyttahub_auth.dart';
import 'package:hyttahub_pocketbase/pocketbase_hyttahub_storage.dart';

void registerOtpPersistence(String cloudRootCollection) {
  const pbUrl = 'https://your-pocketbase-host.example.com';
  final authKey = 'pb_auth:$cloudRootCollection:pocketbase_otp';

  final pbOtp = kIsWeb
      ? PocketBase(pbUrl, httpClientFactory: createPocketbaseHttpClient)
      : PocketBase(
          pbUrl,
          authStore: AsyncAuthStore(
            initial: HydratedBloc.storage.read(authKey) as String?,
            save: (data) => HydratedBloc.storage.write(authKey, data),
            clear: () => HydratedBloc.storage.delete(authKey),
          ),
        );

  PersistenceRegistry.registerImplementation(
    HyttaHubImplementationDescriptor(
      id: 'pocketbase_otp',
      name: 'PocketBase OTP',
      type: StorageEnum.cloud,
      authMode: AuthModeEnum.otp,
      storageBuilder: () => PocketbaseHyttaHubStorage(client: pbOtp),
      authBuilder: () => PocketbaseHyttaHubAuth(
        client: pbOtp,
        useCookieAuth: kIsWeb,
        isPersistedSessionPresent: kIsWeb
            ? null
            : () => HydratedBloc.storage.read(authKey) != null,
      ),
    ),
  );
}
```

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // 1. Register the PocketBase implementation
  registerPersistence();

  // 2. Initialize the platform
  const storage = StorageEnum.cloud;
  await PersistenceRegistry.initializePlatform(storage);

  // 3. Initialize the core Hyttahub framework
  await initializeHyttaHub(
    implementation: HyttaHubImplementation(
      appBuildNumber: 1,
      cloudRootCollection: 'my_app',
      appId: 'com.example.myapp',
      storage: storage,
      implementationId: 'pocketbase',
      authMode: AuthModeEnum.password, // or AuthModeEnum.otp
    ),
    siteScreenRoute: (siteId) => SiteScreenRoute.fullPath(siteId),
  );

  runApp(const MyApp());
}
```

## Storage Implementation

`PocketbaseHyttaHubStorage` implements the core `BaseHyttaHubStorage` API, providing:

*   **Real-time Updates**: Uses PocketBase's Server-Sent Events (SSE) subscription API. 
*   **Batching**: Uses PocketBase's batch service (`createBatch()`) to process operations transactionally in a single HTTP batch request.
*   **File Storage**: Automatically handles site-specific shared assets. Each file is stored as a PocketBase record in a collection named `hyttahub__{appName}__sites__{siteId}__site_files`.
