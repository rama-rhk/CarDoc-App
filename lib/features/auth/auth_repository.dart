import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

/// What went wrong, in terms the UI can turn into a message.
enum AuthFailure { wrongCode, tooManyRequests, noInternet, generic }

class AuthError implements Exception {
  const AuthError(this.failure);
  final AuthFailure failure;
}

/// Email OTP sign-in through Supabase Auth (FR-01, FR-02, FR-03).
class AuthRepository {
  AuthRepository(this._client);
  final SupabaseClient _client;

  Session? get currentSession => _client.auth.currentSession;
  Stream<AuthState> get authChanges => _client.auth.onAuthStateChange;

  /// Sends a 6-digit code. For a new user, full_name and language are stored in
  /// the sign-up metadata and copied into `profiles` by the database trigger.
  Future<void> sendCode({
    required String email,
    String? fullName,
    required String language,
  }) {
    return _guard(
      () => _client.auth.signInWithOtp(
        email: email,
        shouldCreateUser: true,
        data: {
          if (fullName != null) 'full_name': fullName,
          'language': language,
        },
      ),
    );
  }

  Future<void> verifyCode({required String email, required String code}) {
    return _guard(
      () => _client.auth.verifyOTP(
        email: email,
        token: code,
        type: OtpType.email,
      ),
    );
  }

  Future<void> signOut() => _guard(() => _client.auth.signOut());

  String? get email => _client.auth.currentUser?.email;

  /// FR-04: rename from Settings.
  Future<void> updateFullName(String name) => _guard(() async {
    await _client
        .from('profiles')
        .update({'full_name': name})
        .eq('id', _client.auth.currentUser!.id);
  });

  /// The saved interface language ('ar' or 'en'), or null when signed out.
  Future<String?> fetchLanguage() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;
    final row = await _guard(
      () => _client
          .from('profiles')
          .select('language')
          .eq('id', user.id)
          .maybeSingle(),
    );
    return row?['language'] as String?;
  }

  Future<void> updateLanguage(String code) => _guard(() async {
    await _client
        .from('profiles')
        .update({'language': code})
        .eq('id', _client.auth.currentUser!.id);
  });

  /// FR-05: deletes the account and everything linked to it, then signs out
  /// on this device (the session no longer exists on the server).
  Future<void> deleteAccount() => _guard(() async {
    await _client.rpc('delete_my_account');
    await _client.auth.signOut(scope: SignOutScope.local);
  });

  /// Reads the signed-in user's name from `profiles` (protected by RLS).
  Future<String?> fetchFullName() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;
    final row = await _guard(
      () => _client
          .from('profiles')
          .select('full_name')
          .eq('id', user.id)
          .maybeSingle(),
    );
    return row?['full_name'] as String?;
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action().timeout(const Duration(seconds: 20));
    } on AuthApiException catch (e) {
      throw AuthError(_mapAuthError(e));
    } on SocketException {
      throw const AuthError(AuthFailure.noInternet);
    } on AuthRetryableFetchException {
      throw const AuthError(AuthFailure.noInternet);
    } on TimeoutException {
      throw const AuthError(AuthFailure.noInternet);
    } on AuthError {
      rethrow;
    } catch (_) {
      throw const AuthError(AuthFailure.generic);
    }
  }

  static AuthFailure _mapAuthError(AuthApiException e) {
    if (e.statusCode == '429' || e.code == 'over_email_send_rate_limit') {
      return AuthFailure.tooManyRequests;
    }
    if (e.code == 'otp_expired' ||
        e.code == 'invalid_otp' ||
        e.statusCode == '403') {
      return AuthFailure.wrongCode;
    }
    return AuthFailure.generic;
  }
}
