import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wecafe/app.dart';
import 'package:wecafe/core/config/env.dart';
import 'package:wecafe/core/models/menu_item.dart';
import 'package:wecafe/core/router/app_router.dart';
import 'package:wecafe/design_system/preview/customer_preview_views.dart';
import 'package:wecafe/design_system/widgets/empty_error_view.dart';
import 'package:wecafe/features/cafe_info/presentation/providers/cafe_info_providers.dart';
import 'package:wecafe/features/catalog/data/menu_repository.dart';
import 'package:wecafe/features/checkout/data/order_repository.dart';

class _TestMenuRepository implements MenuRepository {
  @override
  Future<MenuFetchResult> fetchAvailableMenus() async {
    return const MenuFetchResult(
      menus: <MenuItem>[
        MenuItem(
          id: 'mc-1',
          name: 'Italian Pasta Carbonara',
          category: 'Main Course',
          price: 45000,
        ),
      ],
      isFromCache: false,
    );
  }

  @override
  Future<List<MenuItem>> getCachedMenus() async => const <MenuItem>[];
}

void main() {
  group('isConnectivityOffline', () {
    test('returns true for empty connectivity results', () {
      expect(isConnectivityOffline(const []), isTrue);
    });

    test('returns true when only ConnectivityResult.none is present', () {
      expect(isConnectivityOffline(const [ConnectivityResult.none]), isTrue);
    });

    test('returns false when wifi is available', () {
      expect(isConnectivityOffline(const [ConnectivityResult.wifi]), isFalse);
    });

    test('returns false when at least one non-none transport is active', () {
      expect(
        isConnectivityOffline(
          const [ConnectivityResult.none, ConnectivityResult.mobile],
        ),
        isFalse,
      );
    });
  });

  group('SplashScreen & LandingScreen', () {
    testWidgets(
      'SplashScreen renders SplashPreview and navigates to /scan on Mulai tap',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: WeCafeApp(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(SplashPreview), findsOneWidget);
        expect(find.text('WeCafe'), findsOneWidget);
        expect(find.text('The Comfy Cafe'), findsOneWidget);
        expect(find.text('Mulai'), findsOneWidget);
        expect(find.text('Kampus Teknik Unhas • Gowa'), findsOneWidget);

        await tester.tap(find.text('Mulai'));
        await tester.pumpAndSettle();

        expect(find.byType(QrEntryPreview), findsOneWidget);
        expect(find.text('Scan Your Table QR'), findsOneWidget);
      },
    );

    testWidgets(
      'LandingScreen NoTable mode hides history, shows notification dialog on Order here, and navigates badge/auth',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: WeCafeApp(),
          ),
        );
        await tester.pumpAndSettle();

        final container = ProviderScope.containerOf(
          tester.element(find.byType(WeCafeApp)),
        );
        final router = container.read(appRouterProvider);

        router.go('/');
        await tester.pumpAndSettle();

        expect(find.byType(LandingDashboardPreview), findsOneWidget);
        expect(find.text('WeCafe here!'), findsOneWidget);
        expect(find.byIcon(Icons.receipt_long_rounded), findsNothing);

        // Tap "Order here" in NoTable mode -> shows NOTIFICATION dialog -> OK -> /scan
        await tester.tap(find.text('Order here'));
        await tester.pumpAndSettle();

        expect(find.text('NOTIFICATION'), findsOneWidget);
        expect(
          find.text('Please take a table before you order'),
          findsOneWidget,
        );

        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();
        expect(find.byType(QrEntryPreview), findsOneWidget);

        // Return to Landing NoTable mode and tap table badge -> /scan
        router.go('/');
        await tester.pumpAndSettle();

        await tester.tap(find.text("Haven't got\na table\nnumber\nyet?"));
        await tester.pumpAndSettle();
        expect(find.byType(QrEntryPreview), findsOneWidget);

        // Return to Landing NoTable mode and tap auth icon -> /auth
        router.go('/');
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.person_outline_rounded));
        await tester.pumpAndSettle();
        expect(find.text('Login WeCafe'), findsOneWidget);
      },
    );

    testWidgets(
      'LandingScreen HaveTable mode shows table badge, history icon, and navigates to /order and /orders/history',
      (WidgetTester tester) async {
        final fakeOrderRepo = FakeOrderRepository();
        addTearDown(fakeOrderRepo.dispose);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              menuRepositoryProvider.overrideWithValue(_TestMenuRepository()),
              orderRepositoryProvider.overrideWithValue(fakeOrderRepo),
            ],
            child: const WeCafeApp(),
          ),
        );
        await tester.pumpAndSettle();

        final container = ProviderScope.containerOf(
          tester.element(find.byType(WeCafeApp)),
        );
        final router = container.read(appRouterProvider);

        router.go('/?table=23');
        await tester.pumpAndSettle();

        expect(find.text('23'), findsOneWidget);
        expect(find.byIcon(Icons.receipt_long_rounded), findsOneWidget);

        // Tap "Order here" -> /order?table=23
        await tester.tap(find.text('Order here'));
        await tester.pumpAndSettle();
        expect(find.byType(MenuCatalogPreview), findsOneWidget);
        expect(find.text('23'), findsOneWidget);

        // Return to HaveTable Landing and tap History icon -> /orders/history
        router.go('/?table=23');
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.receipt_long_rounded));
        await tester.pumpAndSettle();
        expect(find.byType(CustomerOrderHistoryPreview), findsOneWidget);
        expect(find.text('Order History'), findsOneWidget);
      },
    );

    testWidgets(
      'LandingScreen launches Google Maps and Review links and shows SnackBar on failure',
      (WidgetTester tester) async {
        final launchedUris = <Uri>[];
        var shouldSucceed = true;

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              externalUrlLauncherProvider.overrideWithValue((Uri uri) async {
                launchedUris.add(uri);
                return shouldSucceed;
              }),
            ],
            child: const WeCafeApp(),
          ),
        );
        await tester.pumpAndSettle();

        final container = ProviderScope.containerOf(
          tester.element(find.byType(WeCafeApp)),
        );
        container.read(appRouterProvider).go('/');
        await tester.pumpAndSettle();

        // Scroll and tap "alternative link gmaps"
        final gmapsFinder = find.text('alternative link gmaps');
        await tester.ensureVisible(gmapsFinder);
        await tester.pumpAndSettle();
        await tester.tap(gmapsFinder);
        await tester.pumpAndSettle();

        expect(launchedUris, [Uri.parse(Env.googleMapsUrl)]);

        // Scroll and tap "Tulis Review"
        final reviewFinder = find.text('Tulis Review');
        await tester.ensureVisible(reviewFinder);
        await tester.pumpAndSettle();
        await tester.tap(reviewFinder);
        await tester.pumpAndSettle();

        expect(launchedUris, [
          Uri.parse(Env.googleMapsUrl),
          Uri.parse(Env.googleReviewUrl),
        ]);

        // Failure case -> displays SnackBar
        shouldSucceed = false;
        await tester.ensureVisible(gmapsFinder);
        await tester.pumpAndSettle();
        await tester.tap(gmapsFinder);
        await tester.pumpAndSettle();

        expect(find.text('Tidak dapat membuka Google Maps.'), findsOneWidget);
      },
    );

    testWidgets(
      'LandingScreen displays OfflineStatusBanner when offline and invalidates provider on Coba Lagi',
      (WidgetTester tester) async {
        var streamBuildCount = 0;

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              cafeInfoOfflineProvider.overrideWith((ref) {
                streamBuildCount++;
                return Stream<bool>.value(true);
              }),
            ],
            child: const WeCafeApp(),
          ),
        );
        await tester.pumpAndSettle();

        final container = ProviderScope.containerOf(
          tester.element(find.byType(WeCafeApp)),
        );
        container.read(appRouterProvider).go('/');
        await tester.pumpAndSettle();

        expect(find.byType(OfflineStatusBanner), findsOneWidget);
        expect(
          find.text('Mode Offline — Menampilkan data menu tersimpan'),
          findsOneWidget,
        );
        expect(find.text('Coba Lagi'), findsOneWidget);
        final buildsBeforeRetry = streamBuildCount;

        await tester.tap(find.text('Coba Lagi'));
        await tester.pumpAndSettle();

        expect(streamBuildCount, greaterThan(buildsBeforeRetry));
      },
    );
  });
}
