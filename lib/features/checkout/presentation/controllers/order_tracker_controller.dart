import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wecafe/core/models/order_model.dart';
import 'package:wecafe/core/models/order_status.dart';
import 'package:wecafe/features/catalog/presentation/controllers/table_controller.dart';
import 'package:wecafe/features/checkout/data/order_repository.dart';

/// Customer-facing 3-stage progress matching `CustomerOrderStatusPreview`.
enum CustomerOrderStage {
  waitingCashier(0, 'Menunggu Kasir'),
  preparingKitchen(1, 'Diproses Dapur'),
  readyForPickup(2, 'Siap Diambil');

  const CustomerOrderStage(this.stepIndex, this.label);

  final int stepIndex;
  final String label;
}

/// Resolves the 3-stage customer status from an [OrderModel].
CustomerOrderStage resolveCustomerOrderStage(OrderModel order) {
  if (order.kitchenCompleted || order.status == OrderStatus.paid) {
    return CustomerOrderStage.readyForPickup;
  }
  if (order.isPaid || order.status == OrderStatus.preparing) {
    return CustomerOrderStage.preparingKitchen;
  }
  return CustomerOrderStage.waitingCashier;
}

/// Streams live order updates for [orderId] on `/order-status/:id`.
final orderTrackerProvider = StreamProvider.family<OrderModel?, String>((
  ref,
  orderId,
) {
  return ref.watch(orderRepositoryProvider).watchOrder(orderId);
});

/// Fetches recent orders for the active customer/table on `/orders/history`.
final orderHistoryProvider = FutureProvider<List<OrderModel>>((ref) async {
  final tableId = ref.watch(tableControllerProvider).tableId;
  return ref.watch(orderRepositoryProvider).fetchOrderHistory(tableId: tableId);
});
