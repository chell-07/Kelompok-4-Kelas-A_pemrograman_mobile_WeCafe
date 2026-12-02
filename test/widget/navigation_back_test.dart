import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wecafe/app.dart';
import 'package:wecafe/core/models/menu_item.dart';
import 'package:wecafe/core/models/order_item_model.dart';
import 'package:wecafe/core/models/order_model.dart';
import 'package:wecafe/core/models/order_status.dart';
import 'package:wecafe/core/router/app_router.dart';
import 'package:wecafe/design_system/preview/customer_preview_views.dart';
import 'package:wecafe/features/catalog/data/menu_repository.dart';
import 'package:wecafe/features/catalog/presentation/controllers/table_controller.dart';
import 'package:wecafe/features/checkout/data/order_repository.dart';

class _StubMenuRepo implements MenuRepository {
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

final _sampleOrder = OrderModel(
  id: 'ord-23qris01',
  tableId: 23,
  totalPrice: 45000,
  status: OrderStatus.pending,
  createdAt: DateTime(2026, 12, 2, 12, 0),
  paymentMethod: 'Qris',
  items: const <OrderItemModel>[
    OrderItemModel(
      id: 'oi-1',
      orderId: 'ord-23qris01',
      menuId: 'mc-1',
      quantity: 1,
      menu: OrderMenuSnippet(name: 'Italian Pasta Carbonara', price: 45000),
    ),
  ],
);

void main() {
  group('On-screen Back Buttons & Phone System Back', () {
    testWidgets(
      'phone Back button walks back through the full customer flow without exiting',
      (WidgetTester tester) async {
        final fakeOrderRepo = FakeOrderRepository(
          initialOrders: <OrderModel>[_sampleOrder],
        );
        addTearDown(fakeOrderRepo.dispose);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              tableRepositoryProvider.overrideWithValue(FakeTableRepository()),
              menuRepositoryProvider.overrideWithValue(_StubMenuRepo()),
              orderRepositoryProvider.overrideWithValue(fakeOrderRepo),
            ],
            child: const WeCafeApp(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(SplashPreview), findsOneWidget);

        // /splash -> /scan
        await tester.tap(find.text('Mulai'));
        await tester.pumpAndSettle();
        expect(find.byType(QrEntryPreview), findsOneWidget);

        // /scan -> /?table=23
        await tester.enterText(find.byType(TextField), '23');
        await tester.ensureVisible(find.text('Masuk'));
        await tester.tap(find.text('Masuk'));
        await tester.pumpAndSettle();
        expect(find.byType(LandingDashboardPreview), findsOneWidget);

        // /?table=23 -> /order?table=23
        await tester.tap(find.text('Order here'));
        await tester.pumpAndSettle();
        expect(find.byType(MenuCatalogPreview), findsOneWidget);

        // /order?table=23 -> /cart
        await tester.tap(find.byIcon(Icons.add_rounded).first);
        await tester.pumpAndSettle();
        await tester.tap(find.textContaining('Checkout (1 •'));
        await tester.pumpAndSettle();
        expect(find.byType(CartAndBillPreview), findsOneWidget);

        // /cart -> /payment
        await tester.tap(find.text('PAY NOW'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Qris'));
        await tester.pumpAndSettle();
        expect(find.byType(PaymentPreview), findsOneWidget);

        // Walk all the way back using phone system Back button
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(CartAndBillPreview), findsOneWidget);

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(MenuCatalogPreview), findsOneWidget);

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(LandingDashboardPreview), findsOneWidget);

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(QrEntryPreview), findsOneWidget);

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(SplashPreview), findsOneWidget);
      },
    );

    testWidgets(
      'phone Back button on context.go/deep-linked screens routes to fallback instead of closing',
      (WidgetTester tester) async {
        final fakeOrderRepo = FakeOrderRepository(
          initialOrders: <OrderModel>[_sampleOrder],
        );
        addTearDown(fakeOrderRepo.dispose);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              tableRepositoryProvider.overrideWithValue(FakeTableRepository()),
              menuRepositoryProvider.overrideWithValue(_StubMenuRepo()),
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

        // Deep-linked /order-status -> phone Back goes to Landing instead of exiting
        router.go('/order-status/ord-23qris01');
        await tester.pumpAndSettle();
        expect(find.byType(CustomerOrderStatusPreview), findsOneWidget);

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(LandingDashboardPreview), findsOneWidget);

        // Deep-linked /order?table=23 -> on-screen back goes to Landing
        router.go('/order?table=23');
        await tester.pumpAndSettle();
        expect(find.byType(MenuCatalogPreview), findsOneWidget);

        await tester.tap(find.byKey(const Key('screen_back_button')));
        await tester.pumpAndSettle();
        expect(find.byType(LandingDashboardPreview), findsOneWidget);
      },
    );

    testWidgets(
      'on-screen Back buttons work on QrScannerScreen, LandingScreen, OrderStatusScreen, and /auth',
      (WidgetTester tester) async {
        final fakeOrderRepo = FakeOrderRepository(
          initialOrders: <OrderModel>[_sampleOrder],
        );
        addTearDown(fakeOrderRepo.dispose);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              tableRepositoryProvider.overrideWithValue(FakeTableRepository()),
              menuRepositoryProvider.overrideWithValue(_StubMenuRepo()),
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

        // /splash -> /scan -> on-screen back -> /splash
        await tester.tap(find.text('Mulai'));
        await tester.pumpAndSettle();
        expect(find.byType(QrEntryPreview), findsOneWidget);

        await tester.tap(find.byKey(const Key('screen_back_button')));
        await tester.pumpAndSettle();
        expect(find.byType(SplashPreview), findsOneWidget);

        // /splash -> /scan -> /?table=23 -> on-screen back -> /scan
        await tester.tap(find.text('Mulai'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), '23');
        await tester.ensureVisible(find.text('Masuk'));
        await tester.tap(find.text('Masuk'));
        await tester.pumpAndSettle();
        expect(find.byType(LandingDashboardPreview), findsOneWidget);

        await tester.tap(find.byKey(const Key('screen_back_button')));
        await tester.pumpAndSettle();
        expect(find.byType(QrEntryPreview), findsOneWidget);

        // /auth -> on-screen back -> Landing
        router.go('/auth');
        await tester.pumpAndSettle();
        expect(find.text('Login WeCafe'), findsOneWidget);

        await tester.tap(find.byKey(const Key('screen_back_button')));
        await tester.pumpAndSettle();
        expect(find.byType(LandingDashboardPreview), findsOneWidget);

        // /order-status -> on-screen back -> Landing
        router.go('/order-status/ord-23qris01');
        await tester.pumpAndSettle();
        expect(find.byType(CustomerOrderStatusPreview), findsOneWidget);

        await tester.tap(find.byKey(const Key('screen_back_button')));
        await tester.pumpAndSettle();
        expect(find.byType(LandingDashboardPreview), findsOneWidget);
      },
    );
  });
}
