import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:wecafe/app.dart';
import 'package:wecafe/core/models/menu_item.dart';
import 'package:wecafe/core/router/app_router.dart';
import 'package:wecafe/design_system/preview/customer_preview_views.dart';
import 'package:wecafe/design_system/widgets/empty_error_view.dart';
import 'package:wecafe/features/catalog/data/menu_repository.dart';
import 'package:wecafe/features/catalog/presentation/controllers/table_controller.dart';
import 'package:wecafe/features/catalog/presentation/screens/qr_scanner_screen.dart';

class _FakeMenuRepo implements MenuRepository {
  _FakeMenuRepo({
    required this.result,
  });

  final MenuFetchResult result;

  @override
  Future<MenuFetchResult> fetchAvailableMenus() async => result;

  @override
  Future<List<MenuItem>> getCachedMenus() async => result.menus;
}

const _testMenus = <MenuItem>[
  MenuItem(
    id: 'mc-1',
    name: 'Italian Pasta Carbonara',
    category: 'Main Course',
    price: 45000,
  ),
  MenuItem(
    id: 'dr-1',
    name: 'Authentic Matcha',
    category: 'Drink',
    price: 40000,
  ),
];

void main() {
  group('QrScannerScreen', () {
    testWidgets(
      'renders QrEntryPreview, validates manual table, and handles errors',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              tableRepositoryProvider.overrideWithValue(FakeTableRepository()),
            ],
            child: const WeCafeApp(),
          ),
        );
        await tester.pumpAndSettle();

        final container = ProviderScope.containerOf(
          tester.element(find.byType(WeCafeApp)),
        );
        container.read(appRouterProvider).go('/scan');
        await tester.pumpAndSettle();

        expect(find.byType(QrEntryPreview), findsOneWidget);
        expect(find.text('Scan Your Table QR'), findsOneWidget);
        expect(find.byKey(const Key('open_camera_scanner_button')), findsOneWidget);

        // Enter unregistered table 99 -> error banner shown
        await tester.enterText(find.byType(TextField), '99');
        await tester.ensureVisible(find.text('Masuk'));
        await tester.tap(find.text('Masuk'));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('table_error_banner')), findsOneWidget);
        expect(find.text('Meja #99 tidak ditemukan.'), findsOneWidget);

        // Enter valid table 12 -> navigates to Landing HaveTable mode
        await tester.enterText(find.byType(TextField), '12');
        await tester.ensureVisible(find.text('Masuk'));
        await tester.tap(find.text('Masuk'));
        await tester.pumpAndSettle();

        expect(find.byType(LandingDashboardPreview), findsOneWidget);
        expect(find.text('12'), findsOneWidget);
      },
    );

    testWidgets(
      'supports enter without table, login with email, and camera QR callback',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              tableRepositoryProvider.overrideWithValue(FakeTableRepository()),
            ],
            child: const WeCafeApp(),
          ),
        );
        await tester.pumpAndSettle();

        final container = ProviderScope.containerOf(
          tester.element(find.byType(WeCafeApp)),
        );
        final router = container.read(appRouterProvider);

        // Haven't Got a table yet? -> NoTable Landing
        router.go('/scan');
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text("Haven't Got a table yet?"));
        await tester.tap(find.text("Haven't Got a table yet?"));
        await tester.pumpAndSettle();
        expect(find.byType(LandingDashboardPreview), findsOneWidget);
        expect(
          find.text("Haven't got\na table\nnumber\nyet?"),
          findsOneWidget,
        );

        // Login with email -> /auth
        router.go('/scan');
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Login with email'));
        await tester.tap(find.text('Login with email'));
        await tester.pumpAndSettle();
        expect(find.text('Login WeCafe'), findsOneWidget);

        // Camera sheet callback -> parses wecafe://order?table=7 and navigates
        final cameraTestRouter = GoRouter(
          initialLocation: '/scan',
          routes: [
            GoRoute(
              path: '/scan',
              builder: (context, state) => QrScannerScreen(
                cameraSheetBuilder: (sheetContext) => Padding(
                  padding: const EdgeInsets.all(16),
                  child: ElevatedButton(
                    onPressed: () =>
                        Navigator.of(sheetContext).pop('wecafe://order?table=7'),
                    child: const Text('Simulasi QR'),
                  ),
                ),
              ),
            ),
            GoRoute(
              path: '/',
              builder: (context, state) => Scaffold(
                body: Text('Landing Meja #${state.uri.queryParameters['table']}'),
              ),
            ),
          ],
        );
        addTearDown(cameraTestRouter.dispose);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              tableRepositoryProvider.overrideWithValue(FakeTableRepository()),
            ],
            child: MaterialApp.router(
              routerConfig: cameraTestRouter,
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('open_camera_scanner_button')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Simulasi QR'));
        await tester.pumpAndSettle();

        expect(find.text('Landing Meja #7'), findsOneWidget);
      },
    );
  });

  group('MenuCatalogScreen', () {
    testWidgets(
      'loads menus, switches category, searches, updates cart, and checks out',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              tableRepositoryProvider.overrideWithValue(FakeTableRepository()),
              menuRepositoryProvider.overrideWithValue(
                _FakeMenuRepo(
                  result: const MenuFetchResult(
                    menus: _testMenus,
                    isFromCache: false,
                  ),
                ),
              ),
            ],
            child: const WeCafeApp(),
          ),
        );
        await tester.pumpAndSettle();

        final container = ProviderScope.containerOf(
          tester.element(find.byType(WeCafeApp)),
        );
        container.read(appRouterProvider).go('/order?table=23');
        await tester.pumpAndSettle();

        expect(find.byType(MenuCatalogPreview), findsOneWidget);
        expect(find.text('23'), findsOneWidget);
        expect(find.text('Italian Pasta Carbonara'), findsOneWidget);
        expect(find.text('Authentic Matcha'), findsNothing);

        // Tap Checkout while cart is empty -> SnackBar feedback
        await tester.tap(find.text('Checkout'));
        await tester.pumpAndSettle();
        expect(
          find.text('Pilih minimal 1 menu terlebih dahulu.'),
          findsOneWidget,
        );

        // Switch to Drink category
        await tester.tap(find.text('Drink').first);
        await tester.pumpAndSettle();
        expect(find.text('Authentic Matcha'), findsOneWidget);

        // Add Authentic Matcha to cart
        await tester.tap(find.byIcon(Icons.add_rounded).first);
        await tester.pumpAndSettle();
        expect(find.textContaining('Checkout (1 •'), findsOneWidget);

        // Search no matches -> empty view
        await tester.enterText(find.byType(TextFormField), 'menu-tidak-ada');
        await tester.pumpAndSettle();
        expect(find.text('Menu Tidak Ditemukan'), findsOneWidget);

        // Clear search, hide SnackBar, and tap Checkout -> navigates to /cart
        await tester.enterText(find.byType(TextFormField), '');
        ScaffoldMessenger.of(
          tester.element(find.byType(MenuCatalogPreview)),
        ).hideCurrentSnackBar();
        await tester.pumpAndSettle();
        await tester.tap(find.textContaining('Checkout (1 •'));
        await tester.pumpAndSettle();
        expect(find.text('Your Order'), findsOneWidget);
      },
    );

    testWidgets(
      'shows offline cache banner and handles missing table guard',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              tableRepositoryProvider.overrideWithValue(FakeTableRepository()),
              menuRepositoryProvider.overrideWithValue(
                _FakeMenuRepo(
                  result: const MenuFetchResult(
                    menus: _testMenus,
                    isFromCache: true,
                  ),
                ),
              ),
            ],
            child: const WeCafeApp(),
          ),
        );
        await tester.pumpAndSettle();

        final container = ProviderScope.containerOf(
          tester.element(find.byType(WeCafeApp)),
        );
        final router = container.read(appRouterProvider);

        // /order without table -> prompts Scan QR Meja
        router.go('/order');
        await tester.pumpAndSettle();
        expect(find.text('Belum Ada Nomor Meja'), findsOneWidget);
        await tester.tap(find.text('Scan QR Meja'));
        await tester.pumpAndSettle();
        expect(find.byType(QrEntryPreview), findsOneWidget);

        // /order?table=23 with cache fallback -> shows OfflineStatusBanner
        router.go('/order?table=23');
        await tester.pumpAndSettle();
        expect(find.byType(OfflineStatusBanner), findsOneWidget);
      },
    );
  });
}
