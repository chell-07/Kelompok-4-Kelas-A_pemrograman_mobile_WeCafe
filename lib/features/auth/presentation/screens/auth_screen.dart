import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wecafe/core/models/preview_mappers.dart';
import 'package:wecafe/design_system/app_theme.dart';
import 'package:wecafe/design_system/preview/customer_preview_views.dart';
import 'package:wecafe/design_system/preview/preview_models.dart';
import 'package:wecafe/features/auth/presentation/controllers/auth_controller.dart';

/// Smart screen wrapping Member 1's [AuthLoginPreview] for Customer & Staff login.
class AuthScreen extends ConsumerWidget {
  const AuthScreen({
    super.key,
    this.redirectTo,
  });

  /// Route to return to once authentication succeeds for non-staff or allowed target.
  final String? redirectTo;

  String get _customerDestination {
    final target = redirectTo;
    if (target == null ||
        target.isEmpty ||
        target == '/auth' ||
        target.startsWith('/dapur') ||
        target.startsWith('/kasir')) {
      return '/order';
    }
    return target;
  }

  PreviewAuthResult? _handleAuthenticate(
    BuildContext context,
    WidgetRef ref,
    String email,
    String password,
  ) {
    final trimmedEmail = email.trim();
    if (trimmedEmail.isEmpty || !trimmedEmail.contains('@')) {
      return const PreviewAuthResult.failure(
        'Masukkan alamat email yang valid.',
      );
    }
    if (password.length < 6) {
      return const PreviewAuthResult.failure('Password minimal 6 karakter.');
    }

    unawaited(_performLogin(context, ref, trimmedEmail, password));
    return null;
  }

  Future<void> _performLogin(
    BuildContext context,
    WidgetRef ref,
    String email,
    String password,
  ) async {
    final ok = await ref
        .read(authControllerProvider.notifier)
        .login(email: email, password: password);
    if (!context.mounted) {
      return;
    }

    final authState = ref.read(authControllerProvider);
    if (!ok) {
      final msg = authState.errorMessage ?? 'Login gagal.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg)),
      );
      return;
    }

    final snapshot = authState.toRouterSnapshot();
    final staffRoute = snapshot.staffHomeRoute;
    if (staffRoute != null) {
      context.go(staffRoute);
      return;
    }
    context.go(_customerDestination);
  }

  Future<void> _handleGuestContinue(BuildContext context, WidgetRef ref) async {
    final ok = await ref
        .read(authControllerProvider.notifier)
        .continueAsGuest();
    if (ok && context.mounted) {
      context.go(_customerDestination);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            if (authState.isLoading)
              const LinearProgressIndicator(minHeight: 3),
            if (authState.errorMessage != null)
              Container(
                key: const Key('auth_error_banner'),
                width: double.infinity,
                color: AppColors.errorBg,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      color: AppColors.error,
                      size: 18,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        authState.errorMessage!,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.error,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () =>
                          ref.read(authControllerProvider.notifier).clearError(),
                      child: const Text('Tutup'),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: AuthLoginPreview(
                isOffline: false,
                currentEmail: authState.session?.email,
                currentRole: authState.staffProfile?.role.toPreviewUserRole(),
                onAuthenticate: (email, password) =>
                    _handleAuthenticate(context, ref, email, password),
                onBackToEntry: () => context.go('/scan'),
                onRetryOffline: () =>
                    ref.read(authControllerProvider.notifier).clearError(),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              decoration: const BoxDecoration(
                color: AppColors.surfaceSubtle,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const Key('guest_continue_button'),
                      onPressed: authState.isLoading
                          ? null
                          : () => _handleGuestContinue(context, ref),
                      icon: const Icon(Icons.person_outline_rounded, size: 18),
                      label: const Text('Lanjut sebagai Tamu'),
                    ),
                  ),
                  if (authState.isAuthenticated) ...[
                    const SizedBox(width: AppSpacing.sm),
                    TextButton.icon(
                      onPressed: authState.isLoading
                          ? null
                          : () =>
                              ref.read(authControllerProvider.notifier).logout(),
                      icon: const Icon(Icons.logout_rounded, size: 18),
                      label: const Text('Keluar'),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
