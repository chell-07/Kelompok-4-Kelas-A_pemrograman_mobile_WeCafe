import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wecafe/core/models/staff_profile.dart';
import 'package:wecafe/core/router/app_router.dart';
import 'package:wecafe/features/auth/data/auth_repository.dart';

/// Immutable authentication and RBAC state exposed across the application.
class AuthState {
  const AuthState({
    this.session,
    this.isLoading = false,
    this.isInitialized = false,
    this.errorMessage,
  });

  final AuthSession? session;
  final bool isLoading;
  final bool isInitialized;
  final String? errorMessage;

  bool get isAuthenticated => session != null;
  bool get isAnonymous => session?.isAnonymous ?? true;
  StaffProfile? get staffProfile => session?.staffProfile;
  bool get isStaff => session?.isStaff ?? false;
  bool get canAccessKitchen => session?.canAccessKitchen ?? false;
  bool get canAccessCashier => session?.canAccessCashier ?? false;
  bool get isManager => session?.isManager ?? false;

  /// Converts this state into the router snapshot used by `appRouterProvider`.
  RouterAuthSnapshot toRouterSnapshot() {
    return RouterAuthSnapshot(
      isAuthenticated: isAuthenticated,
      isAnonymous: isAnonymous,
      staffProfile: staffProfile,
    );
  }

  AuthState copyWith({
    AuthSession? session,
    bool clearSession = false,
    bool? isLoading,
    bool? isInitialized,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AuthState(
      session: clearSession ? null : (session ?? this.session),
      isLoading: isLoading ?? this.isLoading,
      isInitialized: isInitialized ?? this.isInitialized,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// Riverpod controller managing customer/guest sessions, staff login, and RBAC state.
class AuthController extends Notifier<AuthState> {
  StreamSubscription<AuthSession?>? _authSubscription;
  int _operationEpoch = 0;

  @override
  AuthState build() {
    final repo = ref.watch(authRepositoryProvider);
    _authSubscription?.cancel();
    _authSubscription = repo.watchAuthState().listen((session) {
      state = state.copyWith(
        session: session,
        clearSession: session == null,
        isInitialized: true,
      );
    });
    ref.onDispose(() {
      _authSubscription?.cancel();
    });
    return const AuthState();
  }

  /// Restores an existing session on app startup.
  Future<void> restoreSession() async {
    final epoch = _operationEpoch;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final repo = ref.read(authRepositoryProvider);
      final restored = await repo.restoreSession();
      if (_operationEpoch != epoch) {
        return;
      }
      state = state.copyWith(
        session: restored,
        clearSession: restored == null,
        isLoading: false,
        isInitialized: true,
      );
    } on AuthRepositoryException catch (e) {
      if (_operationEpoch != epoch) {
        return;
      }
      state = state.copyWith(
        isLoading: false,
        isInitialized: true,
        errorMessage: e.message,
      );
    } catch (_) {
      if (_operationEpoch != epoch) {
        return;
      }
      state = state.copyWith(
        isLoading: false,
        isInitialized: true,
        errorMessage: 'Gagal memulihkan sesi pengguna.',
      );
    }
  }

  /// Starts a guest customer session via Supabase Anonymous Auth.
  Future<bool> continueAsGuest() async {
    _operationEpoch++;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final session = await ref.read(authRepositoryProvider).signInAnonymously();
      state = state.copyWith(
        session: session,
        isLoading: false,
        isInitialized: true,
      );
      return true;
    } on AuthRepositoryException catch (e) {
      state = state.copyWith(
        isLoading: false,
        isInitialized: true,
        errorMessage: e.message,
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        isInitialized: true,
        errorMessage: 'Gagal masuk sebagai tamu.',
      );
      return false;
    }
  }

  /// Signs in an existing customer or staff account using email and password.
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    final trimmedEmail = email.trim();
    if (trimmedEmail.isEmpty || !trimmedEmail.contains('@')) {
      state = state.copyWith(errorMessage: 'Masukkan alamat email yang valid.');
      return false;
    }
    if (password.length < 6) {
      state = state.copyWith(errorMessage: 'Password minimal 6 karakter.');
      return false;
    }

    _operationEpoch++;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final session = await ref.read(authRepositoryProvider).signInWithEmail(
            email: trimmedEmail,
            password: password,
          );
      state = state.copyWith(
        session: session,
        isLoading: false,
        isInitialized: true,
      );
      return true;
    } on AuthRepositoryException catch (e) {
      state = state.copyWith(
        isLoading: false,
        isInitialized: true,
        errorMessage: e.message,
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        isInitialized: true,
        errorMessage: 'Gagal masuk ke akun.',
      );
      return false;
    }
  }

  /// Registers a new customer account using email and password.
  Future<bool> register({
    required String email,
    required String password,
  }) async {
    final trimmedEmail = email.trim();
    if (trimmedEmail.isEmpty || !trimmedEmail.contains('@')) {
      state = state.copyWith(errorMessage: 'Masukkan alamat email yang valid.');
      return false;
    }
    if (password.length < 6) {
      state = state.copyWith(errorMessage: 'Password minimal 6 karakter.');
      return false;
    }

    _operationEpoch++;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final session = await ref.read(authRepositoryProvider).signUpWithEmail(
            email: trimmedEmail,
            password: password,
          );
      state = state.copyWith(
        session: session,
        isLoading: false,
        isInitialized: true,
      );
      return true;
    } on AuthRepositoryException catch (e) {
      state = state.copyWith(
        isLoading: false,
        isInitialized: true,
        errorMessage: e.message,
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        isInitialized: true,
        errorMessage: 'Gagal mendaftarkan akun baru.',
      );
      return false;
    }
  }

  /// Logs out of the current session and clears persisted credentials.
  Future<void> logout() async {
    _operationEpoch++;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await ref.read(authRepositoryProvider).signOut();
      state = state.copyWith(
        clearSession: true,
        isLoading: false,
        isInitialized: true,
      );
    } catch (_) {
      state = state.copyWith(
        clearSession: true,
        isLoading: false,
        isInitialized: true,
      );
    }
  }

  /// Clears any displayed auth error message.
  void clearError() {
    state = state.copyWith(clearError: true);
  }
}

/// Provides [AuthController] state across the application.
final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);
