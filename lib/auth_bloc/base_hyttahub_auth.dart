// Copyright (c) 2025 bjorge

import 'package:hyttahub/auth_bloc/hyttahub_auth_user.dart';

/// Define the common interface for authentication
abstract class BaseHyttaHubAuth {
  Future<HyttaHubAuthUser?> getCurrentUser();
  Future<HyttaHubAuthUser?> signInWithEmailAndPassword(String email, String password);
  Future<HyttaHubAuthUser?> createUserWithEmailAndPassword(String email, String password);
  Future<void> signOut();
  Future<void> sendPasswordResetEmail(String email);
  Future<void> deleteAccount();
  Future<void> sendEmailVerification();

  /// Requests a one-time password (OTP) to be sent to [email] and returns the
  /// server-issued OTP identifier (which may be empty if the server hides
  /// whether the email is registered).
  Future<String> requestOtp(String email);

  /// Authenticates using a previously requested [otpId] and the [code] entered
  /// by the user.
  Future<HyttaHubAuthUser?> signInWithOtp(String otpId, String code);
}
