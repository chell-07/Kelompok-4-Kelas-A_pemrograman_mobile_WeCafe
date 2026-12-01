import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:wecafe/app.dart';
import 'package:wecafe/core/models/menu_item.dart';
import 'package:wecafe/core/models/order_item_model.dart';
import 'package:wecafe/core/models/order_model.dart';
import 'package:wecafe/core/models/order_status.dart';
import 'package:wecafe/core/router/app_router.dart';
import 'package:wecafe/design_system/preview/customer_preview_views.dart';
import 'package:wecafe/features/catalog/presentation/controllers/table_controller.dart';
import 'package:wecafe/features/checkout/data/order_repository.dart';
import 'package:wecafe/features/checkout/data/qris_parser.dart';
import 'package:wecafe/features/checkout/presentation/controllers/cart_controller.dart';
import 'package:wecafe/features/checkout/presentation/screens/payment_screen.dart';

String _tlv(String tag, String value) {
  final len = value.length.toString().padLeft(2, '0');
  return '$tag$len$value';
}

String _validQrisPayload() {
  final body = StringBuffer()
    ..write(_tlv('00', '01'))
    ..write(_tlv('01', '11'))
    ..write(_tlv('26', _tlv('00', 'ID.CO.QRIS.WWW') + _tlv('01', '93600911')))
    ..write(_tlv('52', '5812'))
    ..write(_tlv('53', '360'))
    ..write(_tlv('58', 'ID'))
    ..write(_tlv('59', 'WECAFE UNHAS'))
    ..write(_tlv('60', 'GOWA'))
    ..write('6304');
  return '${body.toString()}${QrisParser.computeCrc16Ccitt(body.toString())}';
}

const _matcha = MenuItem(
  id: 'dr-1',
  name: 'Authentic Matcha',
  category: 'Drink',
  price: 40000,
);

void main() {
  group('Checkout Screens Flow', () {
    testWidgets(
      'CartSheetScreen updates qty/notes, picks payment method, submits order to OrderStatusScreen',
      (WidgetTester tester) async {
        final fakeOrderRepo = FakeOrderRepository(initialOrders: const []);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              tableRepositoryProvider.overrideWithValue(FakeTableRepository()),
              orderRepositoryProvider.overrideWithValue(fakeOrderRepo),
            ],
            child: const WeCafeApp(),
          ),
        );
        addTearDown(fakeOrderRepo.dispose);
        await tester.pumpAndSettle();

        final container = ProviderScope.containerOf(
          tester.element(find.byType(WeCafeApp)),
        );
        await container
            .read(tableControllerProvider.notifier)
            .selectTableByNumber(23);
        container.read(cartControllerProvider.notifier).updateQuantity(_matcha, 1);

        container.read(appRouterProvider).go('/cart');
        await tester.pumpAndSettle();

        expect(find.byType(CartAndBillPreview), findsOneWidget);
        expect(find.text('Your Order'), findsOneWidget);
        expect(find.text('Your Bill'), findsOneWidget);

        // Update notes and increment quantity
        await tester.enterText(
          find.byKey(const ValueKey('cart-note-dr-1')),
          'Less ice',
        );
        await tester.tap(find.byIcon(Icons.add_rounded).first);
        await tester.pumpAndSettle();

        expect(find.text('2'), findsOneWidget);
        expect(
          container.read(cartControllerProvider).totalPrice,
          80000,
        );

        // Tap PAY NOW -> dialog -> select Qris -> /payment
        await tester.tap(find.text('PAY NOW'));
        await tester.pumpAndSettle();

        expect(find.text('Choose Your Way To Pay'), findsOneWidget);
        await tester.tap(find.text('Qris'));
        await tester.pumpAndSettle();

        expect(find.byType(PaymentPreview), findsOneWidget);
        expect(find.byKey(const Key('scan_qris_button')), findsOneWidget);

        // Switch to Cash -> hides scan_qris_button, then switch back to Qris
        await tester.tap(find.text('Cash'));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('scan_qris_button')), findsNothing);
        expect(find.text('Kirim Pesanan (Cash)'), findsOneWidget);

        await tester.tap(find.text('Qris'));
        await tester.pumpAndSettle();
        expect(find.text('Kirim Pesanan (Qris)'), findsOneWidget);

        // Confirm checkout -> navigates to OrderStatusScreen
        await tester.tap(find.text('Kirim Pesanan (Qris)'));
        await tester.pumpAndSettle();

        expect(find.byType(CustomerOrderStatusPreview), findsOneWidget);
        expect(find.text('TABLE 23'), findsOneWidget);
        expect(find.text('Qris • Menunggu Pembayaran'), findsOneWidget);
      },
    );

    testWidgets(
      'PaymentScreen handles invalid and valid QRIS scan via scannerPreviewOverride',
      (WidgetTester tester) async {
        final fakeOrderRepo = FakeOrderRepository(initialOrders: const []);
        var nextScanPayload = 'invalid-qris-payload';

        final router = GoRouter(
          initialLocation: '/payment',
          routes: [
            GoRoute(
              path: '/payment',
              builder: (context, state) => PaymentScreen(
                tableNumber: 12,
                scannerPreviewOverride: (sheetContext) => Padding(
                  padding: const EdgeInsets.all(16),
                  child: ElevatedButton(
                    onPressed: () =>
                        Navigator.of(sheetContext).pop(nextScanPayload),
                    child: const Text('Mock Scan QRIS'),
                  ),
                ),
              ),
            ),
            GoRoute(
              path: '/order-status/:id',
              builder: (context, state) => Scaffold(
                body: Text('Status ${state.pathParameters['id']}'),
              ),
            ),
          ],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              orderRepositoryProvider.overrideWithValue(fakeOrderRepo),
            ],
            child: MaterialApp.router(routerConfig: router),
          ),
        );
        addTearDown(() {
          router.dispose();
          fakeOrderRepo.dispose();
        });
        await tester.pumpAndSettle();

        final container = ProviderScope.containerOf(
          tester.element(find.byType(PaymentScreen)),
        );
        container.read(cartControllerProvider.notifier).updateQuantity(_matcha, 1);
        await tester.pumpAndSettle();

        // Simulate invalid QRIS scan -> error banner displayed
        await tester.tap(find.byKey(const Key('scan_qris_button')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Mock Scan QRIS'));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('payment_error_banner')), findsOneWidget);
        expect(
          find.byKey(const Key('qris_verified_banner')),
          findsNothing,
        );

        // Simulate valid EMVCo QRIS scan -> verified banner displayed
        nextScanPayload = _validQrisPayload();
        await tester.tap(find.byKey(const Key('scan_qris_button')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Mock Scan QRIS'));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('payment_error_banner')), findsNothing);
        expect(find.byKey(const Key('qris_verified_banner')), findsOneWidget);
        expect(
          find.descendant(
            of: find.byKey(const Key('qris_verified_banner')),
            matching: find.textContaining('WECAFE UNHAS • GOWA'),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'OrderStatusScreen streams 3-stage updates and OrderHistoryScreen navigates',
      (WidgetTester tester) async {
        final initialOrder = OrderModel(
          id: 'ord-live-01',
          tableId: 23,
          totalPrice: 40000,
          status: OrderStatus.pending,
          createdAt: DateTime(2026, 12, 2, 14, 0),
          paymentMethod: 'Qris',
          isPaid: false,
          kitchenCompleted: false,
          items: const <OrderItemModel>[
            OrderItemModel(
              id: 'oi-1',
              orderId: 'ord-live-01',
              menuId: 'dr-1',
              quantity: 1,
              menu: OrderMenuSnippet(name: 'Authentic Matcha', price: 40000),
            ),
          ],
        );
        final fakeOrderRepo = FakeOrderRepository(
          initialOrders: <OrderModel>[initialOrder],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              tableRepositoryProvider.overrideWithValue(FakeTableRepository()),
              orderRepositoryProvider.overrideWithValue(fakeOrderRepo),
            ],
            child: const WeCafeApp(),
          ),
        );
        addTearDown(fakeOrderRepo.dispose);
        await tester.pumpAndSettle();

        final container = ProviderScope.containerOf(
          tester.element(find.byType(WeCafeApp)),
        );
        final router = container.read(appRouterProvider);

        // Open OrderStatusScreen at stage 0
        router.go('/order-status/ord-live-01');
        await tester.pumpAndSettle();
        expect(find.text('Qris • Menunggu Pembayaran'), findsOneWidget);

        // Cashier confirms payment -> stage 1
        fakeOrderRepo.simulateOrderUpdate(
          initialOrder.copyWith(isPaid: true, status: OrderStatus.preparing),
        );
        await tester.pumpAndSettle();
        expect(find.text('Qris • Pembayaran Lunas'), findsOneWidget);

        // Kitchen confirms finish -> stage 2
        fakeOrderRepo.simulateOrderUpdate(
          initialOrder.copyWith(
            isPaid: true,
            kitchenCompleted: true,
            status: OrderStatus.paid,
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.text('Pesanan kamu sudah siap! Silakan ambil di konter.'),
          findsOneWidget,
        );

        // Navigate to OrderHistoryScreen and select order
        await tester.tap(find.text('History'));
        await tester.pumpAndSettle();

        expect(find.byType(CustomerOrderHistoryPreview), findsOneWidget);
        expect(find.text('Order History'), findsOneWidget);

        await tester.tap(find.text('Meja #23'));
        await tester.pumpAndSettle();
        expect(find.byType(CustomerOrderStatusPreview), findsOneWidget);
      },
    );

    testWidgets(
      'OrderHistoryScreen renders empty state when there are no orders',
      (WidgetTester tester) async {
        final emptyRepo = FakeOrderRepository(initialOrders: const []);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              orderRepositoryProvider.overrideWithValue(emptyRepo),
            ],
            child: const WeCafeApp(),
          ),
        );
        addTearDown(emptyRepo.dispose);
        await tester.pumpAndSettle();

        final container = ProviderScope.containerOf(
          tester.element(find.byType(WeCafeApp)),
        );
        container.read(appRouterProvider).go('/orders/history');
        await tester.pumpAndSettle();

        expect(find.text('Belum Ada Riwayat Pesanan'), findsOneWidget);
      },
    );
  });
}
