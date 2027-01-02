// Copyright (c) 2025 bjorge

import 'dart:convert';
import 'dart:math';

import 'package:pocketbase/pocketbase.dart';
import 'package:hyttahub/auth_bloc/base_hyttahub_auth.dart';
import 'package:hyttahub/auth_bloc/hyttahub_auth_user.dart';

/// A [BaseHyttaHubAuth] implementation backed by PocketBase.
///
/// Authenticates users against PocketBase's built-in `users` collection
/// (or a custom collection name supplied via [collectionName]) using either
/// email/password or email one-time passwords (OTP).
///
/// When [useCookieAuth] is `true` (intended for Flutter Web paired with a
/// PocketBase server that sets an `HttpOnly` `pb_auth` cookie and exposes
/// `GET /api/auth/me` and `POST /api/auth/logout`), [getCurrentUser] restores
/// and refreshes the session from the cookie even if browser script storage
/// (`IndexedDB` / `localStorage`) has been evicted, and [signOut] clears the
/// cookie on the server.
class PocketbaseHyttaHubAuth implements BaseHyttaHubAuth {
  PocketbaseHyttaHubAuth({
    required PocketBase client,
    String collectionName = 'users',
    bool useCookieAuth = false,
    bool autoCreateUser = true,
    bool Function()? isPersistedSessionPresent,
  }) : _client = client,
       _collectionName = collectionName,
       _useCookieAuth = useCookieAuth,
       _autoCreateUser = autoCreateUser,
       _isPersistedSessionPresent = isPersistedSessionPresent;

  final PocketBase _client;
  final String _collectionName;
  final bool _useCookieAuth;
  final bool _autoCreateUser;
  final bool Function()? _isPersistedSessionPresent;

  HyttaHubAuthUser? _mapRecord(RecordModel? record) {
    if (record == null) return null;
    return HyttaHubAuthUser(
      email: record.getStringValue('email'),
      emailVerified: record.getBoolValue('verified'),
      uid: record.id,
    );
  }

  String _generateRandomPassword() {
    final random = Random.secure();
    final bytes = List<int>.generate(32, (_) => random.nextInt(256));
    return base64UrlEncode(bytes);
  }

  @override
  Future<HyttaHubAuthUser?> getCurrentUser() async {
    if (_isPersistedSessionPresent != null && !_isPersistedSessionPresent()) {
      _client.authStore.clear();
    }

    final model = _client.authStore.record;
    if (model != null && _client.authStore.isValid) {
      return _mapRecord(model);
    }

    if (_useCookieAuth) {
      try {
        final me = await _client.send<Map<String, dynamic>>('/api/auth/me');
        if (me['authenticated'] == true) {
          final refreshed = await _client
              .collection(_collectionName)
              .authRefresh();
          return _mapRecord(refreshed.record);
        }
      } on ClientException catch (e) {
        if (e.statusCode == 401 || e.statusCode == 403 || e.statusCode == 404) {
          _client.authStore.clear();
          return null;
        }
        rethrow;
      }
    }

    return null;
  }

  @override
  Future<HyttaHubAuthUser?> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    final auth = await _client
        .collection(_collectionName)
        .authWithPassword(email, password);
    return _mapRecord(auth.record);
  }

  @override
  Future<HyttaHubAuthUser?> createUserWithEmailAndPassword(
    String email,
    String password,
  ) async {
    // Create the user record.
    await _client.collection(_collectionName).create(body: {
      'email': email,
      'password': password,
      'passwordConfirm': password,
    });
    // Sign in and return the auth result. Critically, the auth response
    // reflects the true verified state (set by the server after creation),
    // whereas the create response always returns verified=false.
    final auth = await _client
        .collection(_collectionName)
        .authWithPassword(email, password);
    return _mapRecord(auth.record);
  }

  @override
  Future<String> requestOtp(String email) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (_autoCreateUser) {
      final randomPassword = _generateRandomPassword();
      try {
        await _client.collection(_collectionName).create(
          body: {
            'email': normalizedEmail,
            'password': randomPassword,
            'passwordConfirm': randomPassword,
          },
        );
      } on ClientException catch (e) {
        // 400: user already exists; 403: public signup disabled (pre-seeded mode)
        if (e.statusCode != 400 && e.statusCode != 403) {
          rethrow;
        }
      }
    }

    final response = await _client
        .collection(_collectionName)
        .requestOTP(normalizedEmail);
    return response.otpId;
  }

  @override
  Future<HyttaHubAuthUser?> signInWithOtp(String otpId, String code) async {
    if (otpId.isEmpty) {
      throw StateError('Invalid or expired one-time password.');
    }
    final auth = await _client
        .collection(_collectionName)
        .authWithOTP(otpId, code.trim());
    return _mapRecord(auth.record);
  }

  @override
  Future<void> signOut() async {
    if (_useCookieAuth) {
      try {
        await _client.send('/api/auth/logout', method: 'POST');
      } catch (_) {
        // Clear local auth state even if the network request fails.
      }
    }
    _client.authStore.clear();
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    await _client.collection(_collectionName).requestPasswordReset(email);
  }

  @override
  Future<void> deleteAccount() async {
    final record = _client.authStore.record;
    if (record != null) {
      await _client.collection(_collectionName).delete(record.id);
    }
    await signOut();
  }

  @override
  Future<void> sendEmailVerification() async {
    final record = _client.authStore.record;
    if (record == null) return;
    final email = record.getStringValue('email');
    if (email.isNotEmpty) {
      await _client.collection(_collectionName).requestVerification(email);
    }
  }
}
