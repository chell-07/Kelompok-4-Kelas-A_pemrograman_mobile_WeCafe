import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wecafe/core/models/cart_item.dart';
import 'package:wecafe/core/models/menu_item.dart';
import 'package:wecafe/features/checkout/data/order_repository.dart';
import 'package:wecafe/features/checkout/data/qris_parser.dart';
import 'package:wecafe/features/checkout/presentation/controllers/order_tracker_controller.dart';

/// Immutable shopping cart & payment state for the Customer checkout flow.
@immutable
class CartState {
  const CartState({
    this.items = const <CartItem>[],
    this.paymentMethod = 'Qris',
    this.qrisScanResult,
    this.isSubmitting = false,
    this.errorMessage,
  });

  final List<CartItem> items;
  final String paymentMethod;
  final QrisScanResult? qrisScanResult;
  final bool isSubmitting;
  final String? errorMessage;

  int get totalCount => items.fold<int>(0, (sum, item) => sum + item.quantity);

  int get totalPrice => items.fold<int>(0, (sum, item) => sum + item.subtotal);

  bool get isEmpty => items.isEmpty;

  bool get isQris => paymentMethod.toLowerCase() == 'qris';

  String? get qrisPayload => qrisScanResult?.rawPayload;

  bool get hasVerifiedQris => qrisScanResult != null;

  CartState copyWith({
    List<CartItem>? items,
    String? paymentMethod,
    QrisScanResult? qrisScanResult,
    bool clearQris = false,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
  }) {
    return CartState(
      items: items ?? this.items,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      qrisScanResult:
          clearQris ? null : (qrisScanResult ?? this.qrisScanResult),
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// Riverpod controller managing cart items, notes, payment method (`Cash`/`Qris`),
/// scanned QRIS payload, and order submission.
class CartController extends Notifier<CartState> {
  @override
  CartState build() => const CartState();

  /// Adds, increments, decrements, or removes [menu] by [delta].
  void updateQuantity(MenuItem menu, int delta) {
    final currentItems = state.items;
    final index = currentItems.indexWhere((item) => item.menu.id == menu.id);

    if (index == -1) {
      if (delta <= 0) {
        return;
      }
      state = state.copyWith(
        items: <CartItem>[...currentItems, CartItem(menu: menu, quantity: delta)],
        clearError: true,
      );
      return;
    }

    final existing = currentItems[index];
    final nextQuantity = existing.quantity + delta;
    final updated = List<CartItem>.from(currentItems);
    if (nextQuantity <= 0) {
      updated.removeAt(index);
    } else {
      updated[index] = existing.copyWith(quantity: nextQuantity);
    }
    state = state.copyWith(items: updated, clearError: true);
  }

  /// Updates the optional per-item preparation [notes] for [menuId].
  void updateNotes(String menuId, String notes) {
    final index = state.items.indexWhere((item) => item.menu.id == menuId);
    if (index == -1) {
      return;
    }

    final trimmed = notes.trim();
    final updated = List<CartItem>.from(state.items);
    updated[index] = updated[index].copyWith(
      notes: trimmed.isEmpty ? null : trimmed,
    );
    state = state.copyWith(items: updated);
  }

  /// Switches the active payment method (`'Qris'` or `'Cash'`).
  void setPaymentMethod(String method) {
    final normalized = method.trim().toLowerCase() == 'cash' ? 'Cash' : 'Qris';
    state = state.copyWith(paymentMethod: normalized, clearError: true);
  }

  /// Parses and attaches a scanned QRIS payload to the pending checkout.
  bool applyScannedQris(String rawPayload) {
    final parsed = QrisParser.parse(rawPayload);
    if (parsed == null) {
      state = state.copyWith(
        errorMessage:
            'Kode QRIS tidak valid. Pastikan Anda memindai kode QRIS pembayaran.',
      );
      return false;
    }

    state = state.copyWith(
      paymentMethod: 'Qris',
      qrisScanResult: parsed,
      clearError: true,
    );
    return true;
  }

  /// Removes the currently attached QRIS scan result.
  void clearScannedQris() {
    state = state.copyWith(clearQris: true);
  }

  /// Clears any checkout error banner.
  void clearError() {
    state = state.copyWith(clearError: true);
  }

  /// Clears all items and scanned QRIS metadata from the cart.
  void clearCart() {
    state = const CartState();
  }

  /// Submits the current cart to [OrderRepository] (with offline queue fallback).
  Future<OrderCheckoutResult?> submitOrder({
    required int tableId,
    String? userId,
  }) async {
    if (state.isEmpty) {
      state = state.copyWith(errorMessage: 'Keranjang masih kosong.');
      return null;
    }
    if (state.isSubmitting) {
      return null;
    }

    state = state.copyWith(isSubmitting: true, clearError: true);

    try {
      final result = await ref
          .read(orderRepositoryProvider)
          .createOrder(
            tableId: tableId,
            items: state.items,
            paymentMethod: state.paymentMethod,
            userId: userId,
            qrisPayload: state.isQris ? state.qrisPayload : null,
          );

      state = state.copyWith(
        items: const <CartItem>[],
        clearQris: true,
        isSubmitting: false,
        clearError: true,
      );
      ref.invalidate(orderHistoryProvider);
      return result;
    } on OrderRepositoryException catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: e.message,
      );
      return null;
    } catch (_) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: 'Gagal mengirim pesanan. Silakan coba lagi.',
      );
      return null;
    }
  }
}

/// Provides [CartController] across Catalog and Checkout flows.
final cartControllerProvider = NotifierProvider<CartController, CartState>(
  CartController.new,
);
