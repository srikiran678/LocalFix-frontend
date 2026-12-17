import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../models/localfix_models.dart';

class AuthExceptionFriendly implements Exception {
  const AuthExceptionFriendly(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Handles Supabase authentication (Email/Password, Password Recovery, Phone OTP,
/// session persistence, and role-safe onboarding metadata).
class AuthRepository {
  AuthRepository(this._client);

  final SupabaseClient? _client;

  Session? get currentSession => _client?.auth.currentSession;
  User? get currentUser => _client?.auth.currentUser;

  Stream<AuthState> get onAuthStateChange =>
      _client?.auth.onAuthStateChange ?? const Stream.empty();

  Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    required UserRole role,
    String? city,
    String? address,
  }) async {
    final client = _requireClient();
    final safeRole = role == UserRole.tech ? 'technician' : 'customer';
    try {
      final response = await client.auth.signUp(
        email: email.trim(),
        password: password,
        data: {
          'full_name': fullName.trim(),
          'phone': phone.trim(),
          'role': safeRole,
          if (city != null && city.trim().isNotEmpty) 'city': city.trim(),
          if (address != null && address.trim().isNotEmpty)
            'address': address.trim(),
        },
      );

      if (response.session != null && response.user != null) {
        await _ensureProfileRow(
          client: client,
          user: response.user!,
          fullName: fullName.trim(),
          phone: phone.trim(),
          role: safeRole,
          city: city,
          address: address,
        );
      }
      return response;
    } on AuthException catch (e) {
      throw AuthExceptionFriendly(e.message);
    } catch (e) {
      throw AuthExceptionFriendly('Unable to create account: $e');
    }
  }

  Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final client = _requireClient();
    try {
      return await client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
    } on AuthException catch (e) {
      throw AuthExceptionFriendly(e.message);
    } catch (e) {
      throw AuthExceptionFriendly('Unable to sign in: $e');
    }
  }

  /// Signs in using either a Mobile Number or Email address + Password.
  Future<AuthResponse> signInWithMobileOrEmail({
    required String identifier,
    required String password,
  }) async {
    final client = _requireClient();
    final trimmed = identifier.trim();
    if (trimmed.contains('@')) {
      return signInWithEmail(email: trimmed, password: password);
    }

    // Attempt resolving mobile number -> registered email via backend RPC first
    try {
      final resolved = await client.rpc(
        'resolve_login_identifier',
        params: {'p_identifier': trimmed},
      );
      final email = resolved?.toString().trim() ?? '';
      if (email.isNotEmpty && email.contains('@')) {
        return await signInWithEmail(email: email, password: password);
      }
    } catch (_) {
      // RPC may not be migrated yet; try direct phone+password auth below.
    }

    final normalizedPhone = _normalizeIndianPhone(trimmed);
    try {
      return await client.auth.signInWithPassword(
        phone: normalizedPhone,
        password: password,
      );
    } on AuthException catch (e) {
      final lower = e.message.toLowerCase();
      if (lower.contains('phone') || lower.contains('disabled')) {
        throw const AuthExceptionFriendly(
          'Mobile-number sign in needs your account email until Supabase phone login or resolve_login_identifier RPC is enabled. Try entering your email & password.',
        );
      }
      throw AuthExceptionFriendly(e.message);
    } catch (e) {
      throw AuthExceptionFriendly('Unable to sign in: $e');
    }
  }

  Future<void> sendPasswordRecovery({required String email}) async {
    final client = _requireClient();
    try {
      await client.auth.resetPasswordForEmail(email.trim());
    } on AuthException catch (e) {
      throw AuthExceptionFriendly(e.message);
    } catch (e) {
      throw AuthExceptionFriendly('Could not send reset email: $e');
    }
  }

  Future<void> sendPhoneOtp({required String phone}) async {
    final client = _requireClient();
    final normalized = _normalizeIndianPhone(phone);
    try {
      await client.auth.signInWithOtp(phone: normalized);
    } on AuthException catch (e) {
      if (e.message.toLowerCase().contains('phone') &&
          e.message.toLowerCase().contains('disabled')) {
        throw const AuthExceptionFriendly(
          'Phone OTP login is not enabled on this Supabase project. Please use Email & Password.',
        );
      }
      throw AuthExceptionFriendly(e.message);
    } catch (e) {
      throw AuthExceptionFriendly('Unable to send OTP: $e');
    }
  }

  Future<AuthResponse> verifyPhoneOtp({
    required String phone,
    required String token,
  }) async {
    final client = _requireClient();
    final normalized = _normalizeIndianPhone(phone);
    try {
      return await client.auth.verifyOTP(
        phone: normalized,
        token: token.trim(),
        type: OtpType.sms,
      );
    } on AuthException catch (e) {
      throw AuthExceptionFriendly(e.message);
    } catch (e) {
      throw AuthExceptionFriendly('Invalid OTP code: $e');
    }
  }

  Future<void> signOut() async {
    final client = _client;
    if (client == null) return;
    await client.auth.signOut();
  }

  Future<void> _ensureProfileRow({
    required SupabaseClient client,
    required User user,
    required String fullName,
    required String phone,
    required String role,
    String? city,
    String? address,
  }) async {
    final basePayload = <String, dynamic>{
      'id': user.id,
      'full_name': fullName,
      'phone': phone,
      'email': user.email,
      'role': role,
    };
    try {
      await client.from('profiles').upsert({
        ...basePayload,
        if (city != null && city.isNotEmpty) 'city': city,
        if (address != null && address.isNotEmpty) 'address': address,
      });
    } on PostgrestException {
      // Fallback if city/address columns have not been migrated yet
      await client.from('profiles').upsert(basePayload);
    }
  }

  String _normalizeIndianPhone(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('91') && digits.length == 12) {
      return '+$digits';
    }
    if (digits.length == 10) {
      return '+91$digits';
    }
    return raw.trim().startsWith('+') ? raw.trim() : '+$digits';
  }

  SupabaseClient _requireClient() {
    final client = _client;
    if (client == null) {
      throw const AuthExceptionFriendly('Supabase is not initialized.');
    }
    return client;
  }
}
