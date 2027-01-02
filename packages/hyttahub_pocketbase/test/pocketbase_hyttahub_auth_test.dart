// Copyright (c) 2026 bjorge

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:hyttahub_pocketbase/pocketbase_hyttahub_auth.dart';
import 'package:pocketbase/pocketbase.dart';

String _makeValidJwt() {
  final header = base64Url.encode(utf8.encode(jsonEncode({'alg': 'HS256', 'typ': 'JWT'})));
  final payload = base64Url.encode(
    utf8.encode(
      jsonEncode({
        'exp': DateTime.now().add(const Duration(hours: 1)).millisecondsSinceEpoch ~/ 1000,
      }),
    ),
  );
  return '$header.$payload.sig';
}

void main() {
  group('PocketbaseHyttaHubAuth OTP', () {
    test('requestOtp auto-creates user with random password then requests OTP', () async {
      final calls = <(String, String, Map<String, dynamic>)>[];

      final mockClient = MockClient((request) async {
        final body = request.body.isNotEmpty
            ? jsonDecode(request.body) as Map<String, dynamic>
            : <String, dynamic>{};
        calls.add((request.method, request.url.path, body));

        if (request.url.path == '/api/collections/users/records') {
          return http.Response(
            jsonEncode({'id': 'usr123456789012', 'email': body['email'], 'verified': false}),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.path == '/api/collections/users/request-otp') {
          return http.Response(
            jsonEncode({'otpId': 'otp123456789012'}),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('{}', 404);
      });

      final pb = PocketBase('http://127.0.0.1:8090', httpClientFactory: () => mockClient);
      final auth = PocketbaseHyttaHubAuth(client: pb);

      final otpId = await auth.requestOtp('  Alice@Example.COM ');

      expect(otpId, 'otp123456789012');
      expect(calls.length, 2);

      expect(calls[0].$1, 'POST');
      expect(calls[0].$2, '/api/collections/users/records');
      expect(calls[0].$3['email'], 'alice@example.com');
      expect((calls[0].$3['password'] as String).length, greaterThanOrEqualTo(16));
      expect(calls[0].$3['password'], calls[0].$3['passwordConfirm']);

      expect(calls[1].$1, 'POST');
      expect(calls[1].$2, '/api/collections/users/request-otp');
      expect(calls[1].$3['email'], 'alice@example.com');
    });

    test('requestOtp ignores 400 (existing user) and 403 (signup disabled) during auto-create', () async {
      for (final createStatus in [400, 403]) {
        final mockClient = MockClient((request) async {
          if (request.url.path == '/api/collections/users/records') {
            return http.Response(
              jsonEncode({'message': 'cannot create'}),
              createStatus,
              headers: {'content-type': 'application/json'},
            );
          }
          if (request.url.path == '/api/collections/users/request-otp') {
            return http.Response(
              jsonEncode({'otpId': 'otp-existing'}),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          return http.Response('{}', 404);
        });

        final pb = PocketBase('http://127.0.0.1:8090', httpClientFactory: () => mockClient);
        final auth = PocketbaseHyttaHubAuth(client: pb, autoCreateUser: true);

        final otpId = await auth.requestOtp('alice@example.com');
        expect(otpId, 'otp-existing');
      }
    });

    test('requestOtp skips record creation when autoCreateUser is false', () async {
      final paths = <String>[];
      final mockClient = MockClient((request) async {
        paths.add(request.url.path);
        return http.Response(
          jsonEncode({'otpId': 'otp-only'}),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final pb = PocketBase('http://127.0.0.1:8090', httpClientFactory: () => mockClient);
      final auth = PocketbaseHyttaHubAuth(client: pb, autoCreateUser: false);

      final otpId = await auth.requestOtp('alice@example.com');
      expect(otpId, 'otp-only');
      expect(paths, ['/api/collections/users/request-otp']);
    });

    test('signInWithOtp authenticates, populates authStore, and rejects empty otpId', () async {
      final token = _makeValidJwt();
      Map<String, dynamic>? capturedBody;

      final mockClient = MockClient((request) async {
        if (request.url.path == '/api/collections/users/auth-with-otp') {
          capturedBody = jsonDecode(request.body) as Map<String, dynamic>;
          return http.Response(
            jsonEncode({
              'token': token,
              'record': {
                'id': 'usr123456789012',
                'collectionId': '_pb_users_auth_',
                'collectionName': 'users',
                'email': 'alice@example.com',
                'verified': true,
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('{}', 404);
      });

      final pb = PocketBase('http://127.0.0.1:8090', httpClientFactory: () => mockClient);
      final auth = PocketbaseHyttaHubAuth(client: pb);

      await expectLater(auth.signInWithOtp('', '12345678'), throwsA(isA<StateError>()));

      final user = await auth.signInWithOtp('otp-1', ' 12345678 ');
      expect(capturedBody, {'otpId': 'otp-1', 'password': '12345678'});
      expect(user, isNotNull);
      expect(user!.email, 'alice@example.com');
      expect(user.emailVerified, isTrue);
      expect(user.uid, 'usr123456789012');
      expect(pb.authStore.isValid, isTrue);
    });
  });

  group('PocketbaseHyttaHubAuth cookie & persisted session support', () {
    test('getCurrentUser restores session via /api/auth/me + auth-refresh when useCookieAuth is true', () async {
      final token = _makeValidJwt();
      final paths = <String>[];

      final mockClient = MockClient((request) async {
        paths.add('${request.method} ${request.url.path}');
        if (request.url.path == '/api/auth/me') {
          return http.Response(
            jsonEncode({
              'authenticated': true,
              'id': 'usr123456789012',
              'email': 'alice@example.com',
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.path == '/api/collections/users/auth-refresh') {
          return http.Response(
            jsonEncode({
              'token': token,
              'record': {
                'id': 'usr123456789012',
                'collectionId': '_pb_users_auth_',
                'collectionName': 'users',
                'email': 'alice@example.com',
                'verified': true,
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('{}', 404);
      });

      final pb = PocketBase('http://127.0.0.1:8090', httpClientFactory: () => mockClient);
      final auth = PocketbaseHyttaHubAuth(client: pb, useCookieAuth: true);

      final user = await auth.getCurrentUser();
      expect(user, isNotNull);
      expect(user!.email, 'alice@example.com');
      expect(user.uid, 'usr123456789012');
      expect(pb.authStore.isValid, isTrue);
      expect(paths, ['GET /api/auth/me', 'POST /api/collections/users/auth-refresh']);
    });

    test('getCurrentUser returns null without auth-refresh when /api/auth/me is unauthenticated', () async {
      final paths = <String>[];
      final mockClient = MockClient((request) async {
        paths.add('${request.method} ${request.url.path}');
        return http.Response(
          jsonEncode({'authenticated': false}),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final pb = PocketBase('http://127.0.0.1:8090', httpClientFactory: () => mockClient);
      final auth = PocketbaseHyttaHubAuth(client: pb, useCookieAuth: true);

      expect(await auth.getCurrentUser(), isNull);
      expect(paths, ['GET /api/auth/me']);
    });

    test('signOut and deleteAccount call POST /api/auth/logout when useCookieAuth is true', () async {
      final token = _makeValidJwt();
      final calls = <String>[];

      final mockClient = MockClient((request) async {
        calls.add('${request.method} ${request.url.path}');
        if (request.url.path == '/api/auth/logout') {
          return http.Response(
            jsonEncode({'ok': true}),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.method == 'DELETE' && request.url.path == '/api/collections/users/records/usr123456789012') {
          return http.Response('', 204);
        }
        return http.Response('{}', 404);
      });

      final pb = PocketBase('http://127.0.0.1:8090', httpClientFactory: () => mockClient);
      pb.authStore.save(
        token,
        RecordModel.fromJson({
          'id': 'usr123456789012',
          'collectionId': '_pb_users_auth_',
          'collectionName': 'users',
          'email': 'alice@example.com',
          'verified': true,
        }),
      );
      final auth = PocketbaseHyttaHubAuth(client: pb, useCookieAuth: true);

      await auth.signOut();
      expect(pb.authStore.isValid, isFalse);
      expect(calls, ['POST /api/auth/logout']);

      calls.clear();
      pb.authStore.save(
        token,
        RecordModel.fromJson({
          'id': 'usr123456789012',
          'collectionId': '_pb_users_auth_',
          'collectionName': 'users',
          'email': 'alice@example.com',
          'verified': true,
        }),
      );
      await auth.deleteAccount();
      expect(pb.authStore.isValid, isFalse);
      expect(calls, [
        'DELETE /api/collections/users/records/usr123456789012',
        'POST /api/auth/logout',
      ]);
    });

    test('isPersistedSessionPresent returning false clears native authStore', () async {
      final token = _makeValidJwt();
      var hasPersisted = true;

      final pb = PocketBase('http://127.0.0.1:8090');
      pb.authStore.save(
        token,
        RecordModel.fromJson({
          'id': 'usr123456789012',
          'email': 'alice@example.com',
          'verified': true,
        }),
      );
      final auth = PocketbaseHyttaHubAuth(
        client: pb,
        isPersistedSessionPresent: () => hasPersisted,
      );

      expect((await auth.getCurrentUser())?.email, 'alice@example.com');

      hasPersisted = false;
      expect(await auth.getCurrentUser(), isNull);
      expect(pb.authStore.isValid, isFalse);
    });
  });
}
