import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wecafe/core/models/cart_item.dart';
import 'package:wecafe/core/models/menu_item.dart';
import 'package:wecafe/core/models/order_model.dart';
import 'package:wecafe/core/models/order_status.dart';
import 'package:wecafe/features/checkout/data/order_repository.dart';
import 'package:wecafe/features/checkout/data/qris_parser.dart';
import 'package:wecafe/features/checkout/presentation/controllers/cart_controller.dart';
import 'package:wecafe/features/checkout/presentation/controllers/order_tracker_controller.dart';

class _InMemoryPendingOrderQueue implements PendingOrderQueueDataSource {
  final List<Map<String, dynamic>> entries = <Map<String, dynamic>>[];

  @override
  Future<int> enqueuePendingOrder({
    required int tableId,
    required String itemsJson,
    String? userId,
    String paymentMethod = 'Qris',
  }) async {
    entries.add(<String, dynamic>{
      'table_id': tableId,
      'items_json': itemsJson,
      'user_id': userId,
      'payment_method': paymentMethod,
    });
    return entries.length;
  }
}

String _tlv(String tag, String value) {
  final len = value.length.toString().padLeft(2, '0');
  return '$tag$len$value';
}

String _buildValidEmvQris({
  String merchantName = 'WECAFE UNHAS',
  String merchantCity = 'GOWA',
  String? amount,
}) {
  final body = StringBuffer()
    ..write(_tlv('00', '01'))
    ..write(_tlv('01', '11'))
    ..write(_tlv('26', _tlv('00', 'ID.CO.QRIS.WWW') + _tlv('01', '93600911')))
    ..write(_tlv('52', '5812'))
    ..write(_tlv('53', '360'))
    ..write(amount != null ? _tlv('54', amount) : '')
    ..write(_tlv('58', 'ID'))
    ..write(_tlv('59', merchantName))
    ..write(_tlv('60', merchantCity))
    ..write('6304');
  final crc = QrisParser.computeCrc16Ccitt(body.toString());
  return '${body.toString()}$crc';
}

const _carbonara = MenuItem(
  id: 'mc-1',
  name: 'Italian Pasta Carbonara',
  category: 'Main Course',
  price: 45000,
);

const _matcha = MenuItem(
  id: 'dr-1',
  name: 'Authentic Matcha',
  category: 'Drink',
  price: 40000,
);

void main() {
  group('QrisParser', () {
    test('parses valid EMVCo QRIS payload with valid CRC-16', () {
      final raw = _buildValidEmvQris(amount: '45000');

      final result = QrisParser.parse(raw);

      expect(result, isNotNull);
      expect(result!.isEmvQris, isTrue);
      expect(result.merchantName, 'WECAFE UNHAS');
      expect(result.merchantCity, 'GOWA');
      expect(result.amount, 45000);
      expect(result.isCrcValid, isTrue);
      expect(result.displayLabel, 'WECAFE UNHAS • GOWA');
    });

    test('rejects EMVCo QRIS payload with corrupted CRC', () {
      final valid = _buildValidEmvQris();
      final corrupted = '${valid.substring(0, valid.length - 4)}FFFF';

      expect(QrisParser.parse(corrupted), isNull);
    });

    test('parses valid payment URI fallback and rejects non-QRIS strings', () {
      final uriResult = QrisParser.parse(
        'qris://pay.id/wecafe?merchant=WeCafe%20POS&amount=85000',
      );
      expect(uriResult, isNotNull);
      expect(uriResult!.isEmvQris, isFalse);
      expect(uriResult.merchantName, 'WeCafe POS');
      expect(uriResult.amount, 85000);

      expect(QrisParser.parse(''), isNull);
      expect(QrisParser.parse('23'), isNull);
      expect(QrisParser.parse('wecafe://order?table=23'), isNull);
      expect(QrisParser.parse('hello-world'), isNull);
    });
  });

  group('CartController', () {
    test('manages quantities, notes, payment method, and QRIS payload', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final controller = container.read(cartControllerProvider.notifier);

      controller.updateQuantity(_carbonara, 1);
      controller.updateQuantity(_matcha, 2);
      controller.updateNotes(_matcha.id, '  Less ice  ');
      controller.setPaymentMethod('Cash');

      var state = container.read(cartControllerProvider);
      expect(state.totalCount, 3);
      expect(state.totalPrice, 45000 + 80000);
      expect(state.paymentMethod, 'Cash');
      expect(state.isQris, isFalse);
      expect(state.items[1].notes, 'Less ice');

      // Invalid QRIS sets errorMessage
      final badScan = controller.applyScannedQris('wecafe://order?table=5');
      expect(badScan, isFalse);
      expect(container.read(cartControllerProvider).errorMessage, isNotNull);

      // Valid QRIS switches back to Qris and attaches scan result
      final validQris = _buildValidEmvQris();
      final goodScan = controller.applyScannedQris(validQris);
      expect(goodScan, isTrue);
      state = container.read(cartControllerProvider);
      expect(state.isQris, isTrue);
      expect(state.hasVerifiedQris, isTrue);
      expect(state.qrisPayload, validQris);
      expect(state.errorMessage, isNull);

      // Decrement carbonara to 0 removes it
      controller.updateQuantity(_carbonara, -1);
      expect(container.read(cartControllerProvider).items.length, 1);
    });

    test('submitOrder submits cart, clears state, and rejects empty cart', () async {
      final repo = FakeOrderRepository();
      final container = ProviderContainer(
        overrides: [
          orderRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(() {
        repo.dispose();
        container.dispose();
      });

      final controller = container.read(cartControllerProvider.notifier);

      // Empty cart rejected
      final emptyResult = await controller.submitOrder(tableId: 23);
      expect(emptyResult, isNull);
      expect(
        container.read(cartControllerProvider).errorMessage,
        'Keranjang masih kosong.',
      );

      controller.updateQuantity(_carbonara, 1);
      controller.applyScannedQris(_buildValidEmvQris());

      final result = await controller.submitOrder(tableId: 23);
      expect(result, isNotNull);
      expect(result!.isQueuedOffline, isFalse);
      expect(result.order.tableId, 23);
      expect(result.order.totalPrice, 45000);
      expect(result.order.paymentMethod, 'Qris');

      final after = container.read(cartControllerProvider);
      expect(after.isEmpty, isTrue);
      expect(after.hasVerifiedQris, isFalse);
      expect(after.isSubmitting, isFalse);
    });
  });

  group('OrderRepository & resolveCustomerOrderStage', () {
    test('FakeOrderRepository handles online createOrder and offline queue fallback', () async {
      final queue = _InMemoryPendingOrderQueue();
      final repo = FakeOrderRepository(
        offlineQueue: queue,
        initialOrders: const <OrderModel>[],
      );
      addTearDown(repo.dispose);

      // Online create
      final onlineResult = await repo.createOrder(
        tableId: 5,
        items: const <CartItem>[CartItem(menu: _carbonara, quantity: 2)],
        paymentMethod: 'Cash',
      );
      expect(onlineResult.isQueuedOffline, isFalse);
      expect(onlineResult.order.totalPrice, 90000);
      expect(queue.entries, isEmpty);

      // Offline fallback create
      repo.simulateOffline = true;
      final offlineResult = await repo.createOrder(
        tableId: 6,
        items: const <CartItem>[CartItem(menu: _matcha, quantity: 1)],
        paymentMethod: 'Qris',
      );
      expect(offlineResult.isQueuedOffline, isTrue);
      expect(offlineResult.order.id, startsWith('local-'));
      expect(queue.entries.length, 1);
      expect(queue.entries.first['table_id'], 6);
      expect(queue.entries.first['payment_method'], 'Qris');
    });

    test('resolveCustomerOrderStage maps 3 pay-first stages accurately', () {
      final base = OrderModel(
        id: 'ord-1',
        tableId: 1,
        totalPrice: 45000,
        status: OrderStatus.pending,
        createdAt: DateTime(2026, 12, 2, 10, 0),
        isPaid: false,
        kitchenCompleted: false,
      );

      expect(
        resolveCustomerOrderStage(base),
        CustomerOrderStage.waitingCashier,
      );
      expect(
        resolveCustomerOrderStage(
          base.copyWith(isPaid: true, status: OrderStatus.preparing),
        ),
        CustomerOrderStage.preparingKitchen,
      );
      expect(
        resolveCustomerOrderStage(
          base.copyWith(
            isPaid: true,
            kitchenCompleted: true,
            status: OrderStatus.paid,
          ),
        ),
        CustomerOrderStage.readyForPickup,
      );
    });
  });
}
