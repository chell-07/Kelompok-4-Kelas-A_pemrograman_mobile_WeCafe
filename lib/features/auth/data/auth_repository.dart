import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wecafe/core/config/env.dart';
import 'package:wecafe/core/database/supabase_provider.dart';
import 'package:wecafe/core/models/staff_profile.dart';
import 'package:wecafe/design_system/preview/preview_models.dart';

/// Immutable representation of an authenticated customer, guest, or staff session.
@immutable
class AuthSession {
  const AuthSession({
    required this.userId,
    this.email,
    required this.isAnonymous,
    this.refreshToken,
    this.staffProfile,
  });

  final String userId;
  final String? email;
  final bool isAnonymous;
  final String? refreshToken;
  final StaffProfile? staffProfile;

  bool get isStaff => staffProfile != null;
  bool get canAccessKitchen => staffProfile?.canAccessKitchen ?? false;
  bool get canAccessCashier => staffProfile?.canAccessCashier ?? false;
  bool get isManager => staffProfile?.isManager ?? false;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuthSession &&
          runtimeType == other.runtimeType &&
          userId == other.userId &&
          email == other.email &&
          isAnonymous == other.isAnonymous &&
          refreshToken == other.refreshToken &&
          staffProfile == other.staffProfile;

  @override
  int get hashCode => Object.hash(
    userId,
    email,
    isAnonymous,
    refreshToken,
    staffProfile,
  );
}

/// Backward-compatible alias referenced by early customer-session contracts.
typedef CustomerSession = AuthSession;

/// Domain exception thrown by [AuthRepository] implementations.
class AuthRepositoryException implements Exception {
  const AuthRepositoryException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Contract for customer and staff authentication, RBAC lookup, and session persistence.
abstract interface class AuthRepository {
  /// Restores an existing session from Supabase or encrypted local storage.
  Future<AuthSession?> restoreSession();

  /// Emits session changes over the lifecycle of the application.
  Stream<AuthSession?> watchAuthState();

  /// Signs the customer in as an anonymous guest user.
  Future<AuthSession> signInAnonymously();

  /// Signs in an existing customer or staff account using email and password.
  ///
  /// Automatically resolves any matching `public.karyawan` profile for RBAC.
  Future<AuthSession> signInWithEmail({
    required String email,
    required String password,
  });

  /// Registers a new customer account using email and password.
  Future<AuthSession> signUpWithEmail({
    required String email,
    required String password,
  });

  /// Signs out and clears persisted session credentials.
  Future<void> signOut();
}

/// Supabase-backed [AuthRepository] with `public.karyawan` RBAC resolution
/// and [FlutterSecureStorage] offline session persistence.
class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client, this._storage);

  static const _keyUserId = 'wecafe_auth_user_id';
  static const _keyEmail = 'wecafe_auth_email';
  static const _keyIsAnonymous = 'wecafe_auth_is_anonymous';
  static const _keyRefreshToken = 'wecafe_auth_refresh_token';
  static const _keyStaffNama = 'wecafe_auth_staff_nama';
  static const _keyStaffRole = 'wecafe_auth_staff_role';

  final SupabaseClient _client;
  final FlutterSecureStorage _storage;

  @override
  Future<AuthSession?> restoreSession() async {
    final current = _client.auth.currentSession;
    if (current != null) {
      final staff = await _fetchStaffProfile(current.user);
      final session = _toAuthSession(
        current.user,
        current.refreshToken,
        staffProfile: staff,
      );
      await _persistSession(session);
      return session;
    }

    final stored = await _readStoredSession();
    if (stored == null) {
      return null;
    }

    final refreshToken = stored.refreshToken;
    if (refreshToken == null || refreshToken.isEmpty) {
      return stored;
    }

    try {
      final response = await _client.auth.setSession(refreshToken);
      final restoredSession = response.session;
      final restoredUser = response.user ?? restoredSession?.user;
      if (restoredUser != null) {
        final staff =
            await _fetchStaffProfile(restoredUser) ?? stored.staffProfile;
        final session = _toAuthSession(
          restoredUser,
          restoredSession?.refreshToken ?? refreshToken,
          staffProfile: staff,
        );
        await _persistSession(session);
        return session;
      }
      await _clearStoredSession();
      return null;
    } on AuthRetryableFetchException {
      // Offline / transient network error: keep stored session & RBAC snapshot.
      return stored;
    } on AuthException {
      await _clearStoredSession();
      return null;
    } catch (_) {
      return stored;
    }
  }

  @override
  Stream<AuthSession?> watchAuthState() {
    return _client.auth.onAuthStateChange.asyncMap((event) async {
      final session = event.session;
      if (session != null) {
        final stored = await _readStoredSession();
        final staff =
            await _fetchStaffProfile(session.user) ??
            (stored?.userId == session.user.id ? stored?.staffProfile : null);
        final mapped = _toAuthSession(
          session.user,
          session.refreshToken,
          staffProfile: staff,
        );
        await _persistSession(mapped);
        return mapped;
      }
      if (event.event == AuthChangeEvent.signedOut) {
        await _clearStoredSession();
        return null;
      }
      return _readStoredSession();
    });
  }

  @override
  Future<AuthSession> signInAnonymously() async {
    try {
      final response = await _client.auth.signInAnonymously();
      final user = response.user ?? response.session?.user;
      if (user == null) {
        throw const AuthRepositoryException(
          'Gagal membuat sesi tamu. Silakan coba lagi.',
        );
      }
      final session = _toAuthSession(
        user,
        response.session?.refreshToken,
      );
      await _persistSession(session);
      return session;
    } on AuthException catch (e) {
      throw AuthRepositoryException(_mapSupabaseError(e));
    } on AuthRepositoryException {
      rethrow;
    } catch (_) {
      throw const AuthRepositoryException(
        'Tidak dapat terhubung untuk memulai sesi tamu.',
      );
    }
  }

  @override
  Future<AuthSession> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      final user = response.user ?? response.session?.user;
      if (user == null) {
        throw const AuthRepositoryException(
          'Login gagal. Periksa email dan password Anda.',
        );
      }
      final staff = await _fetchStaffProfile(user);
      final session = _toAuthSession(
        user,
        response.session?.refreshToken,
        staffProfile: staff,
      );
      await _persistSession(session);
      return session;
    } on AuthException catch (e) {
      throw AuthRepositoryException(_mapSupabaseError(e));
    } on AuthRepositoryException {
      rethrow;
    } catch (_) {
      throw const AuthRepositoryException(
        'Terjadi kendala koneksi saat mencoba masuk.',
      );
    }
  }

  @override
  Future<AuthSession> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email.trim(),
        password: password,
      );
      final user = response.user;
      final rawSession = response.session;
      if (user == null) {
        throw const AuthRepositoryException(
          'Pendaftaran gagal. Silakan coba kembali.',
        );
      }
      if (rawSession == null) {
        throw const AuthRepositoryException(
          'Pendaftaran berhasil. Silakan konfirmasi email Anda lalu masuk.',
        );
      }
      final staff = await _fetchStaffProfile(user);
      final session = _toAuthSession(
        user,
        rawSession.refreshToken,
        staffProfile: staff,
      );
      await _persistSession(session);
      return session;
    } on AuthException catch (e) {
      throw AuthRepositoryException(_mapSupabaseError(e));
    } on AuthRepositoryException {
      rethrow;
    } catch (_) {
      throw const AuthRepositoryException(
        'Terjadi kendala koneksi saat mendaftarkan akun.',
      );
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } catch (_) {
      // Ensure local session cleanup always completes even when offline.
    } finally {
      await _clearStoredSession();
    }
  }

  Future<StaffProfile?> _fetchStaffProfile(User user) async {
    if (user.isAnonymous) {
      return null;
    }
    try {
      final row = await _client
          .from('karyawan')
          .select('id, nama, role')
          .eq('id', user.id)
          .maybeSingle();
      if (row == null) {
        return null;
      }
      return StaffProfile.fromJson(Map<String, dynamic>.from(row));
    } catch (_) {
      return null;
    }
  }

  AuthSession _toAuthSession(
    User user,
    String? refreshToken, {
    StaffProfile? staffProfile,
  }) {
    return AuthSession(
      userId: user.id,
      email: user.email,
      isAnonymous: user.isAnonymous,
      refreshToken: refreshToken,
      staffProfile: staffProfile,
    );
  }

  Future<void> _persistSession(AuthSession session) async {
    await _storage.write(key: _keyUserId, value: session.userId);
    await _storage.write(
      key: _keyIsAnonymous,
      value: session.isAnonymous.toString(),
    );
    if (session.email != null) {
      await _storage.write(key: _keyEmail, value: session.email);
    } else {
      await _storage.delete(key: _keyEmail);
    }
    if (session.refreshToken != null) {
      await _storage.write(key: _keyRefreshToken, value: session.refreshToken);
    } else {
      await _storage.delete(key: _keyRefreshToken);
    }
    final staff = session.staffProfile;
    if (staff != null) {
      await _storage.write(key: _keyStaffNama, value: staff.nama);
      await _storage.write(key: _keyStaffRole, value: staff.role.name);
    } else {
      await _storage.delete(key: _keyStaffNama);
      await _storage.delete(key: _keyStaffRole);
    }
  }

  Future<AuthSession?> _readStoredSession() async {
    final userId = await _storage.read(key: _keyUserId);
    if (userId == null || userId.isEmpty) {
      return null;
    }
    final email = await _storage.read(key: _keyEmail);
    final isAnonymousRaw = await _storage.read(key: _keyIsAnonymous);
    final refreshToken = await _storage.read(key: _keyRefreshToken);
    final staffNama = await _storage.read(key: _keyStaffNama);
    final staffRoleRaw = await _storage.read(key: _keyStaffRole);

    StaffProfile? staffProfile;
    if (staffNama != null && staffNama.isNotEmpty && staffRoleRaw != null) {
      final parsedRole = StaffRole.values.where((r) => r.name == staffRoleRaw);
      if (parsedRole.isNotEmpty) {
        staffProfile = StaffProfile(
          id: userId,
          nama: staffNama,
          role: parsedRole.first,
        );
      }
    }

    return AuthSession(
      userId: userId,
      email: email,
      isAnonymous: isAnonymousRaw == 'true',
      refreshToken: refreshToken,
      staffProfile: staffProfile,
    );
  }

  Future<void> _clearStoredSession() async {
    await _storage.delete(key: _keyUserId);
    await _storage.delete(key: _keyEmail);
    await _storage.delete(key: _keyIsAnonymous);
    await _storage.delete(key: _keyRefreshToken);
    await _storage.delete(key: _keyStaffNama);
    await _storage.delete(key: _keyStaffRole);
  }

  String _mapSupabaseError(AuthException error) {
    final msg = error.message.toLowerCase();
    if (msg.contains('invalid login credentials')) {
      return 'Email atau password salah.';
    }
    if (msg.contains('user already registered')) {
      return 'Email sudah terdaftar. Silakan masuk.';
    }
    if (msg.contains('password should be at least')) {
      return 'Password minimal 6 karakter.';
    }
    if (msg.contains('anonymous')) {
      return 'Login tamu belum diaktifkan pada server Supabase.';
    }
    return error.message;
  }
}

/// In-memory fake [AuthRepository] for unit/widget tests & local demo mode.
///
/// Recognizes Member 1's demo credentials (`dapur@gmail.com` / `dapur123`,
/// `kasir@gmail.com` / `kasir123`) plus `manager@gmail.com` / `manager123`.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({
    AuthSession? initialSession,
    this.errorMessage,
  }) : _currentSession = initialSession;

  AuthSession? _currentSession;
  String? errorMessage;
  final StreamController<AuthSession?> _controller =
      StreamController<AuthSession?>.broadcast();

  @override
  Future<AuthSession?> restoreSession() async => _currentSession;

  @override
  Stream<AuthSession?> watchAuthState() => _controller.stream;

  @override
  Future<AuthSession> signInAnonymously() async {
    _throwIfConfigured();
    _currentSession = const AuthSession(
      userId: 'guest-fake-001',
      isAnonymous: true,
      refreshToken: 'fake-guest-refresh',
    );
    _controller.add(_currentSession);
    return _currentSession!;
  }

  @override
  Future<AuthSession> signInWithEmail({
    required String email,
    required String password,
  }) async {
    _throwIfConfigured();
    final normalizedEmail = email.trim().toLowerCase();
    final trimmedPassword = password.trim();

    if (normalizedEmail == PreviewTestAccounts.kitchenEmail) {
      if (trimmedPassword != PreviewTestAccounts.kitchenPassword) {
        throw const AuthRepositoryException(
          'Password salah untuk akun dapur.',
        );
      }
      _currentSession = AuthSession(
        userId: 'staff-dapur-001',
        email: normalizedEmail,
        isAnonymous: false,
        refreshToken: 'fake-dapur-refresh',
        staffProfile: const StaffProfile(
          id: 'staff-dapur-001',
          nama: 'Staf Dapur WeCafe',
          role: StaffRole.dapur,
        ),
      );
      _controller.add(_currentSession);
      return _currentSession!;
    }

    if (normalizedEmail == PreviewTestAccounts.cashierEmail) {
      if (trimmedPassword != PreviewTestAccounts.cashierPassword) {
        throw const AuthRepositoryException(
          'Password salah untuk akun kasir.',
        );
      }
      _currentSession = AuthSession(
        userId: 'staff-kasir-001',
        email: normalizedEmail,
        isAnonymous: false,
        refreshToken: 'fake-kasir-refresh',
        staffProfile: const StaffProfile(
          id: 'staff-kasir-001',
          nama: 'Kasir WeCafe',
          role: StaffRole.kasir,
        ),
      );
      _controller.add(_currentSession);
      return _currentSession!;
    }

    if (normalizedEmail == 'manager@gmail.com') {
      if (trimmedPassword != 'manager123') {
        throw const AuthRepositoryException(
          'Password salah untuk akun manager.',
        );
      }
      _currentSession = AuthSession(
        userId: 'staff-manager-001',
        email: normalizedEmail,
        isAnonymous: false,
        refreshToken: 'fake-manager-refresh',
        staffProfile: const StaffProfile(
          id: 'staff-manager-001',
          nama: 'Reinheart (Manager)',
          role: StaffRole.manager,
        ),
      );
      _controller.add(_currentSession);
      return _currentSession!;
    }

    _currentSession = AuthSession(
      userId: 'user-fake-001',
      email: normalizedEmail,
      isAnonymous: false,
      refreshToken: 'fake-user-refresh',
    );
    _controller.add(_currentSession);
    return _currentSession!;
  }

  @override
  Future<AuthSession> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    _throwIfConfigured();
    _currentSession = AuthSession(
      userId: 'user-fake-002',
      email: email.trim().toLowerCase(),
      isAnonymous: false,
      refreshToken: 'fake-signup-refresh',
    );
    _controller.add(_currentSession);
    return _currentSession!;
  }

  @override
  Future<void> signOut() async {
    _currentSession = null;
    _controller.add(null);
  }

  void dispose() {
    _controller.close();
  }

  void _throwIfConfigured() {
    if (errorMessage != null) {
      throw AuthRepositoryException(errorMessage!);
    }
  }
}

/// Provides the platform-backed [FlutterSecureStorage] instance.
final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage();
});

/// Provides the active [AuthRepository] implementation.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  if (!Env.isConfigured) {
    debugPrint(
      '[WeCafe] SUPABASE_URL / SUPABASE_ANON_KEY belum disetel; '
      'menggunakan FakeAuthRepository sementara.',
    );
    final fake = FakeAuthRepository();
    ref.onDispose(fake.dispose);
    return fake;
  }

  return SupabaseAuthRepository(
    ref.watch(supabaseClientProvider),
    ref.watch(secureStorageProvider),
  );
});
