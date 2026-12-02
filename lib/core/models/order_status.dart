import 'package:freezed_annotation/freezed_annotation.dart';

/// Official order lifecycle states in `public.orders`.
@JsonEnum()
enum OrderStatus {
  pending('Menunggu Kasir'),
  preparing('Diproses Dapur'),
  served('Sudah Diantar'),
  paid('Siap Diambil / Selesai');

  const OrderStatus(this.label);

  /// User-facing Indonesian status label.
  final String label;
}
