import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wecafe/core/models/staff_profile.dart';
import 'package:wecafe/design_system/app_theme.dart';
import 'package:wecafe/features/cafe_info/presentation/screens/landing_screen.dart';
import 'package:wecafe/features/cafe_info/presentation/screens/splash_screen.dart';

/// Minimal authentication & RBAC snapshot consumed by [appRouterProvider].
///
/// In Phase 2, [routerAuthSnapshotProvider] will be backed directly by
/// `authControllerProvider`.
@immutable
class RouterAuthSnapshot {
  const RouterAuthSnapshot({
    this.isAuthenticated = false,
    this.isAnonymous = true,
    this.staffProfile,
  });

  final bool isAuthenticated;
  final bool isAnonymous;
  final StaffProfile? staffProfile;

  bool get isStaff => staffProfile != null;
  bool get canAccessKitchen => staffProfile?.canAccessKitchen ?? false;
  bool get canAccessCashier => staffProfile?.canAccessCashier ?? false;
  bool get isManager => staffProfile?.isManager ?? false;

  /// Default landing route after staff login based on role.
  String? get staffHomeRoute {
    final role = staffProfile?.role;
    if (role == null) return null;
    if (role.canAccessCashier) return '/kasir';
    if (role.canAccessKitchen) return '/dapur';
    return null;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RouterAuthSnapshot &&
          runtimeType == other.runtimeType &&
          isAuthenticated == other.isAuthenticated &&
          isAnonymous == other.isAnonymous &&
          staffProfile == other.staffProfile;

  @override
  int get hashCode => Object.hash(isAuthenticated, isAnonymous, staffProfile);
}

/// Provides the current auth/RBAC state to [appRouterProvider].
///
/// Overridden/wired to `authControllerProvider` in Phase 2 and in widget tests.
final routerAuthSnapshotProvider = Provider<RouterAuthSnapshot>((ref) {
  return const RouterAuthSnapshot();
});

class _RouterRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}

/// Normalizes supported WeCafe / OZEIS deep links into internal router paths.
///
/// Supported schemes:
/// - `wecafe://order?table=N`
/// - `ozeis://order?table=N`
String? normalizeOrderDeepLink(Uri uri) {
  final isCustomOrderDeepLink =
      (uri.scheme == 'wecafe' || uri.scheme == 'ozeis') &&
      (uri.host == 'order' || uri.path == '/order');
  if (!isCustomOrderDeepLink) {
    return null;
  }

  final tableParam = uri.queryParameters['table']?.trim();
  if (tableParam != null && tableParam.isNotEmpty) {
    return '/order?table=${Uri.encodeQueryComponent(tableParam)}';
  }
  return '/order';
}

int? _parsePositiveTableParam(String? raw) {
  final parsed = int.tryParse(raw?.trim() ?? '');
  return (parsed != null && parsed > 0) ? parsed : null;
}

/// Computes the redirect target for GoRouter based on [uri], [matchedLocation],
/// and the active [auth] RBAC snapshot.
String? resolveAppRedirect({
  required Uri uri,
  required String matchedLocation,
  required RouterAuthSnapshot auth,
}) {
  // 1. Normalize custom-scheme deep links (`wecafe://order?table=N`, `ozeis://order?table=N`).
  final normalizedDeepLink = normalizeOrderDeepLink(uri);
  if (normalizedDeepLink != null) {
    return normalizedDeepLink;
  }

  // 2. RBAC guard for Kitchen Mode (`/dapur`).
  if (matchedLocation == '/dapur' || matchedLocation.startsWith('/dapur/')) {
    if (!auth.isAuthenticated) {
      return '/auth?redirect=${Uri.encodeComponent(uri.toString())}';
    }
    if (!auth.canAccessKitchen) {
      return auth.canAccessCashier ? '/kasir' : '/';
    }
  }

  // 3. RBAC guard for Cashier Mode (`/kasir`).
  if (matchedLocation == '/kasir' || matchedLocation.startsWith('/kasir/')) {
    if (!auth.isAuthenticated) {
      return '/auth?redirect=${Uri.encodeComponent(uri.toString())}';
    }
    if (!auth.canAccessCashier) {
      return auth.canAccessKitchen ? '/dapur' : '/';
    }
  }

  // 4. Auto-redirect authenticated staff after login from `/auth`.
  if (matchedLocation == '/auth' && auth.isAuthenticated && !auth.isAnonymous) {
    final redirectParam = uri.queryParameters['redirect'];
    if (redirectParam != null && redirectParam.isNotEmpty) {
      final isDapurTarget = redirectParam.startsWith('/dapur');
      final isKasirTarget = redirectParam.startsWith('/kasir');
      if (isDapurTarget && !auth.canAccessKitchen) {
        return auth.staffHomeRoute ?? '/';
      }
      if (isKasirTarget && !auth.canAccessCashier) {
        return auth.staffHomeRoute ?? '/';
      }
      return redirectParam;
    }

    final staffRoute = auth.staffHomeRoute;
    if (staffRoute != null) {
      return staffRoute;
    }
    return '/';
  }

  return null;
}

/// Provides the application's single [GoRouter] instance with deep link
/// normalization (`wecafe://order?table=N`, `ozeis://order?table=N`) and
/// RBAC route guards for `/dapur` and `/kasir`.
final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier();
  ref.listen<RouterAuthSnapshot>(
    routerAuthSnapshotProvider,
    (_, _) => refreshNotifier.refresh(),
  );
  ref.onDispose(refreshNotifier.dispose);

  final router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final auth = ref.read(routerAuthSnapshotProvider);
      return resolveAppRedirect(
        uri: state.uri,
        matchedLocation: state.matchedLocation,
        auth: auth,
      );
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/',
        builder: (context, state) => LandingScreen(
          tableNumber: _parsePositiveTableParam(
            state.uri.queryParameters['table'],
          ),
        ),
      ),
      GoRoute(
        path: '/auth',
        builder: (context, state) => _PhasePlaceholderScreen(
          title: 'Login WeCafe',
          description:
              'Auth screen akan disambungkan ke AuthLoginPreview pada Fase 2 (Member 2).'
              '${state.uri.queryParameters['redirect'] != null ? '\nRedirect: ${state.uri.queryParameters['redirect']}' : ''}',
        ),
      ),
      GoRoute(
        path: '/scan',
        builder: (context, state) => _PhasePlaceholderScreen(
          title: 'Scan QR Meja',
          description:
              'QR Scanner screen akan disambungkan ke QrEntryPreview + MobileScanner pada Fase 2 (Member 2).',
          actions: [
            OutlinedButton(
              onPressed: () => context.go('/'),
              child: const Text('Masuk Tanpa Meja (Landing)'),
            ),
            FilledButton(
              onPressed: () => context.go('/?table=23'),
              child: const Text('Simulasi Meja #23 (Landing)'),
            ),
          ],
        ),
      ),
      GoRoute(
        path: '/order',
        builder: (context, state) {
          final tableParam = state.uri.queryParameters['table'];
          return _PhasePlaceholderScreen(
            title: tableParam != null && tableParam.isNotEmpty
                ? 'Menu Katalog • Meja #$tableParam'
                : 'Menu Katalog',
            description:
                'Menu catalog screen akan disambungkan ke MenuCatalogPreview pada Fase 2 (Member 2).',
          );
        },
      ),
      GoRoute(
        path: '/dapur',
        builder: (context, state) => const _PhasePlaceholderScreen(
          title: 'Kitchen Mode',
          description:
              'Kitchen dashboard akan disambungkan ke KitchenDashboardPreview pada Fase 2 (Member 2).',
        ),
      ),
      // Placeholder routes reserved for Member 3 (checkout & cashier).
      GoRoute(
        path: '/cart',
        builder: (context, state) => const _PhasePlaceholderScreen(
          title: 'Your Order',
          description:
              'Halaman keranjang & tagihan akan disambungkan ke CartAndBillPreview oleh Member 3.',
        ),
      ),
      GoRoute(
        path: '/payment',
        builder: (context, state) => const _PhasePlaceholderScreen(
          title: 'Payment (Cash / Qris)',
          description:
              'Halaman pembayaran akan disambungkan ke PaymentPreview oleh Member 3.',
        ),
      ),
      GoRoute(
        path: '/order-status/:id',
        builder: (context, state) {
          final orderId = state.pathParameters['id'] ?? '-';
          return _PhasePlaceholderScreen(
            title: 'Status Pesanan #$orderId',
            description:
                'Pelacakan status realtime akan disambungkan ke CustomerOrderStatusPreview oleh Member 3.',
          );
        },
      ),
      GoRoute(
        path: '/orders/history',
        builder: (context, state) => const _PhasePlaceholderScreen(
          title: 'Riwayat Pesanan',
          description:
              'Riwayat pesanan akan disambungkan ke CustomerOrderHistoryPreview oleh Member 3.',
        ),
      ),
      GoRoute(
        path: '/kasir',
        builder: (context, state) => const _PhasePlaceholderScreen(
          title: 'Cashier Mode',
          description:
              'Dashboard kasir (PayUp & Daily Total) akan disambungkan oleh Member 3.',
        ),
      ),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
});

class _PhasePlaceholderScreen extends StatelessWidget {
  const _PhasePlaceholderScreen({
    required this.title,
    required this.description,
    this.actions = const <Widget>[],
  });

  final String title;
  final String description;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                description,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              if (actions.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  alignment: WrapAlignment.center,
                  children: actions,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
