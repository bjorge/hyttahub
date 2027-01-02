## Persistence Registration

HyttaHub is persistence-agnostic and uses a dynamic registration system. This allows you to support multiple providers for the same storage type (e.g., both Firebase and PocketBase for cloud storage) and switch between them at runtime.

In your application's `main.dart`, register your implementations using `PersistenceRegistry` before calling `initializeHyttaHub`:

```dart
import 'package:hyttahub/proto/hyttahub_implementation.pb.dart';
import 'package:hyttahub/utilities/persistence_registries.dart';
import 'package:hyttahub_firebase/firebase_hyttahub_auth.dart';
import 'package:hyttahub_firebase/firestore_hyttahub_storage.dart';
import 'package:hyttahub_pocketbase/pocketbase_hyttahub_auth.dart';
import 'package:hyttahub_pocketbase/pocketbase_hyttahub_storage.dart';
import 'package:pocketbase/pocketbase.dart';

void registerPersistence() {
  // Register a Firebase implementation
  PersistenceRegistry.registerImplementation(HyttaHubImplementationDescriptor(
    id: 'firebase',
    name: 'Firebase Cloud',
    type: StorageEnum.cloud,
    storageBuilder: () => FirestoreHyttaHubStorage(),
    authBuilder: () => FirebaseHyttaHubAuth(),
  ));

  // Register a PocketBase implementation (email + password)
  final pb = PocketBase('http://127.0.0.1:8090');
  PersistenceRegistry.registerImplementation(HyttaHubImplementationDescriptor(
    id: 'pocketbase',
    name: 'PocketBase (local)',
    type: StorageEnum.cloud,
    storageBuilder: () => PocketbaseHyttaHubStorage(client: pb),
    authBuilder: () => PocketbaseHyttaHubAuth(client: pb),
  ));

  // Register a PocketBase OTP implementation (email-only one-time password)
  // On web, pass createPocketbaseHttpClient + useCookieAuth: true for HttpOnly cookie persistence.
  final pbOtp = PocketBase(
    'http://127.0.0.1:8090',
    httpClientFactory: createPocketbaseHttpClient,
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
    ),
  ));

  // Register built-in providers (Memory/Local) to make them selectable in the UI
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
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerPersistence();
  
  // Load saved implementation ID from storage or default to 'memory'
  final implementationId = 'memory'; 
  final descriptor = PersistenceRegistry.getImplementation(implementationId);

  await initializeHyttaHub(
    implementation: HyttaHubImplementation(
      storage: descriptor?.type ?? StorageEnum.memory,
      implementationId: implementationId,
      // ... other options
    ),
    // ...
  );
}
```

### How it Works:
- **Custom Builders**: Provide `storageBuilder` and `authBuilder` to use your custom implementation classes.
- **Built-in Fallbacks**: If you omit the builders (as shown in the 'memory' and 'local' examples above), the library falls back to its internal `InMemoryHyttaHubStorage` and `HydratedHyttaHubStorage` defaults.
- **Runtime Switching**: The `PlatformCubit` manages the active `implementationId`, allowing the user to switch providers through the `HyttaHubAppBarActions` picker.
