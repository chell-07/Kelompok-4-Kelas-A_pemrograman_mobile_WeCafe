import 'package:supabase_flutter/supabase_flutter.dart';

import '../advance_dart.dart';
import '../models/cafe_account.dart';

class CafeAuthRepository {
  CafeAuthRepository(this._client);

  final SupabaseClient _client;

  Stream<CafeAccount?> get authStateChanges => _client.auth.onAuthStateChange
      .map((event) => event.session?.user)
      .asyncMap((user) => user == null ? null : _resolveAccount(user));

  Future<CafeAccount> signIn({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = _normalizeEmail(email);
    final response = await _client.auth.signInWithPassword(
      email: normalizedEmail,
      password: password,
    );
    final user = response.user;
    if (response.session == null || user == null) {
      throw StateError('Supabase authentication returned no user.');
    }
    return _resolveAccount(user);
  }

  Future<CafeAccount?> currentAccount() async {
    final session = _client.auth.currentSession;
    final user = _client.auth.currentUser;
    if (session == null || user == null) return null;
    return _resolveAccount(user);
  }

  Future<CafeAccount?> registerCustomer({
    required String username,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = _normalizeEmail(email);
    final trimmedUsername = username.trim();
    if (trimmedUsername.isEmpty) {
      throw const FormatException('Username is required.');
    }

    final response = await _client.auth.signUp(
      email: normalizedEmail,
      password: password,
      data: {'nama': trimmedUsername},
    );
    final user = response.user;
    if (user == null) {
      throw StateError('Supabase registration returned no user.');
    }
    if (response.session == null) return null;
    return _resolveAccount(user);
  }

  Future<CafeAccount> continueAsGuest() async {
    final response = await _client.auth.signInAnonymously();
    final user = response.user;
    if (user == null) {
      throw StateError('Supabase guest sign-in returned no user.');
    }
    return _resolveAccount(user);
  }

  Future<void> signOut() => _client.auth.signOut();

  Future<CafeAccount> _resolveAccount(User user) async {
    if (user.isAnonymous) {
      return CafeAccount(
        id: user.id,
        email: user.email,
        displayName: 'Pengunjung',
        role: UserRole.customer,
        isGuest: true,
      );
    }

    var profile = await _fetchProfile(user.id);
    if (profile == null) {
      await _client
          .from('users')
          .upsert(
            {
              'id': user.id,
              'email': user.email,
              'nama': _profileName(user),
              'role': 'customer',
            },
            onConflict: 'id',
            ignoreDuplicates: true,
          );
      profile = await _fetchProfile(user.id);
    }
    if (profile == null) {
      throw AccountProfileNotFoundException(user.id);
    }

    final role = UserRole.fromRaw(profile['role'] as String?);
    final profileName = profile['nama'];

    return CafeAccount(
      id: user.id,
      displayName: profileName is String && profileName.trim().isNotEmpty
          ? profileName
          : _profileName(user),
      email: user.email,
      role: role,
      isGuest: false,
    );
  }

  Future<Map<String, dynamic>?> _fetchProfile(String userId) async {
    final row = await _client
        .from('users')
        .select('role, nama')
        .eq('id', userId)
        .maybeSingle();
    return row == null ? null : Map<String, dynamic>.from(row);
  }

  String _profileName(User user) {
    final metadataName = user.userMetadata?['nama'];
    if (metadataName is String && metadataName.trim().isNotEmpty) {
      return metadataName.trim();
    }

    final emailPrefix = user.email?.split('@').first.trim();
    return emailPrefix == null || emailPrefix.isEmpty
        ? 'Pengunjung'
        : emailPrefix;
  }

  String _normalizeEmail(String email) {
    final normalized = email.trim().toLowerCase();
    if (normalized.isEmpty || !normalized.contains('@')) {
      throw const FormatException('Masukkan alamat email yang valid.');
    }
    return normalized;
  }

  static String messageForAuthException(
    AuthException error, {
    required bool registering,
  }) {
    return switch (error.code) {
      'invalid_credentials' => 'Email atau password salah.',
      'email_not_confirmed' =>
        'Email belum dikonfirmasi. Periksa kotak masuk email Anda.',
      'email_exists' ||
      'user_already_exists' => 'Email sudah terdaftar. Silakan login.',
      'weak_password' =>
        'Password terlalu lemah. Gunakan password yang lebih kuat.',
      'invalid_email' => 'Format email tidak valid.',
      'over_email_send_rate_limit' || 'over_request_rate_limit' =>
        'Terlalu banyak percobaan. Coba lagi beberapa saat.',
      _ => '${registering ? 'Pendaftaran' : 'Login'} gagal: ${error.message}',
    };
  }
}

class AccountProfileNotFoundException implements Exception {
  const AccountProfileNotFoundException(this.userId);

  final String userId;
}
