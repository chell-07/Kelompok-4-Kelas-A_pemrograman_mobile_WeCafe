import 'package:flutter/material.dart';

import '../design_system/app_theme.dart';

/// Generic asynchronous operation result modeled with a Dart 3 `sealed class`
/// for exhaustive pattern matching across repositories and controllers.
sealed class AppResult<T> {
  const AppResult();

  R when<R>({
    required R Function(T data) success,
    required R Function(String message, Object? cause) failure,
  }) {
    return switch (this) {
      AppSuccess<T>(:final data) => success(data),
      AppFailure<T>(:final message, :final cause) => failure(message, cause),
    };
  }
}

final class AppSuccess<T> extends AppResult<T> {
  const AppSuccess(this.data);
  final T data;
}

final class AppFailure<T> extends AppResult<T> {
  const AppFailure(this.message, [this.cause]);
  final String message;
  final Object? cause;
}

/// Generic repository contract demonstrating Dart generics across data layers.
abstract interface class Repository<T, ID> {
  Future<AppResult<List<T>>> fetchAll();
  Future<AppResult<T?>> fetchById(ID id);
}

/// App destinations resolved from Supabase `users.role`.
enum UserRole {
  customer('Pengunjung'),
  cashier('Kasir Mode'),
  kitchen('Kitchen Mode'),
  admin('Admin Mode');

  const UserRole(this.label);
  final String label;

  bool get isAdmin => this == UserRole.admin;

  static UserRole fromRaw(String? rawRole) {
    final normalized = (rawRole ?? '').trim().toLowerCase();
    return switch (normalized) {
      'admin' => UserRole.admin,
      'customer' => UserRole.customer,
      'kasir' => UserRole.cashier,
      'kitchen' => UserRole.kitchen,
      _ => throw FormatException('Unsupported users.role: $normalized'),
    };
  }
}

/// Enhanced Dart 3 enum representing the 4 order lifecycle statuses stored in
/// Supabase `public.orders.status`.
enum OrderStatus {
  pending(
    dbValue: 'pending',
    label: 'Menunggu Kasir',
    stageIndex: 0,
    isPaid: false,
    isKitchenCompleted: false,
  ),
  preparing(
    dbValue: 'preparing',
    label: 'Diproses Dapur',
    stageIndex: 1,
    isPaid: true,
    isKitchenCompleted: false,
  ),
  served(
    dbValue: 'served',
    label: 'Siap Diambil',
    stageIndex: 2,
    isPaid: true,
    isKitchenCompleted: true,
  ),
  paid(
    dbValue: 'paid',
    label: 'Dibayar',
    stageIndex: 1,
    isPaid: true,
    isKitchenCompleted: false,
  );

  const OrderStatus({
    required this.dbValue,
    required this.label,
    required this.stageIndex,
    required this.isPaid,
    required this.isKitchenCompleted,
  });

  final String dbValue;
  final String label;
  final int stageIndex;
  final bool isPaid;
  final bool isKitchenCompleted;

  static OrderStatus fromDb(String? value) {
    return switch ((value ?? '').trim().toLowerCase()) {
      'preparing' => OrderStatus.preparing,
      'served' => OrderStatus.served,
      'paid' => OrderStatus.paid,
      _ => OrderStatus.pending,
    };
  }
}

/// Extension helpers for Rupiah currency formatting and timestamps.
extension RupiahFormatExt on int {
  String toRupiah({String symbol = 'Rp '}) {
    final digits = abs().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final fromRight = digits.length - i;
      buffer.write(digits[i]);
      if (fromRight > 1 && fromRight % 3 == 1) {
        buffer.write('.');
      }
    }
    return '${this < 0 ? '-' : ''}$symbol${buffer.toString()}';
  }
}

extension DateTimeLabelExt on DateTime {
  String toHhMm() {
    final local = toLocal();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }
}

/// Visual defaults per menu category since Supabase `menus` stores only
/// `id`, `name`, `category`, `price`, `image_url`, and `is_available`.
IconData iconForMenuCategory(String category) {
  return switch (category.trim().toLowerCase()) {
    'coffee' => Icons.coffee_rounded,
    'non-coffee' || 'drink' => Icons.local_cafe_rounded,
    'snack' => Icons.bakery_dining_rounded,
    'food' || 'main course' => Icons.dinner_dining_rounded,
    'our signature' => Icons.auto_awesome_rounded,
    _ => Icons.restaurant_menu_rounded,
  };
}

Color swatchForMenuCategory(String category) {
  return switch (category.trim().toLowerCase()) {
    'coffee' => const Color(0xFFF4EAE1),
    'non-coffee' || 'drink' => const Color(0xFFE5F4E8),
    'snack' => const Color(0xFFFFF5DB),
    'food' || 'main course' => const Color(0xFFFFE8DF),
    _ => AppColors.blushSoft,
  };
}
