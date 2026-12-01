import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wecafe/design_system/app_theme.dart';
import 'package:wecafe/design_system/widgets/empty_error_view.dart';
import 'package:wecafe/features/auth/presentation/controllers/auth_controller.dart';

/// Role capability required to render a protected route or widget.
enum GuardedRole {
  staff,
  kitchen,
  cashier,
  manager,
}

/// Widget-level RBAC guard protecting internal Staff screens and actions.
class RoleGuard extends ConsumerWidget {
  const RoleGuard({
    super.key,
    required this.requiredRole,
    required this.child,
    this.fallback,
  });

  final GuardedRole requiredRole;
  final Widget child;
  final Widget? fallback;

  bool _isAuthorized(AuthState auth) {
    if (!auth.isAuthenticated) {
      return false;
    }
    return switch (requiredRole) {
      GuardedRole.staff => auth.isStaff,
      GuardedRole.kitchen => auth.canAccessKitchen,
      GuardedRole.cashier => auth.canAccessCashier,
      GuardedRole.manager => auth.isManager,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    if (_isAuthorized(authState)) {
      return child;
    }

    if (fallback != null) {
      return fallback!;
    }

    final roleName = switch (requiredRole) {
      GuardedRole.staff => 'Staf Internal',
      GuardedRole.kitchen => 'Kitchen Mode (Dapur / Manager)',
      GuardedRole.cashier => 'Cashier Mode (Kasir / Manager)',
      GuardedRole.manager => 'Manager',
    };

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: EmptyErrorView.error(
            icon: Icons.lock_outline_rounded,
            title: 'Akses Dibatasi',
            message: authState.isAuthenticated
                ? 'Akun Anda tidak memiliki izin untuk membuka $roleName.'
                : 'Silakan login sebagai $roleName untuk melanjutkan.',
            actionLabel: authState.isAuthenticated
                ? 'Kembali ke Beranda'
                : 'Login Staff',
            onAction: () => context.go(authState.isAuthenticated ? '/' : '/auth'),
          ),
        ),
      ),
    );
  }
}
