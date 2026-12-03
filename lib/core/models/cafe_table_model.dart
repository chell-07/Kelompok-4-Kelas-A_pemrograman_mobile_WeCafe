import 'package:freezed_annotation/freezed_annotation.dart';

part 'cafe_table_model.freezed.dart';
part 'cafe_table_model.g.dart';

enum CafeTableStatus {
  available,
  occupied;

  String get label => switch (this) {
    CafeTableStatus.available => 'Tersedia',
    CafeTableStatus.occupied => 'Terisi',
  };

  static CafeTableStatus fromDb(String value) {
    return switch (value.trim().toLowerCase()) {
      'available' => CafeTableStatus.available,
      'occupied' => CafeTableStatus.occupied,
      _ => throw FormatException('Unknown table status: $value'),
    };
  }
}

@freezed
abstract class CafeTableModel with _$CafeTableModel {
  const factory CafeTableModel({
    required int id,
    @JsonKey(name: 'table_number') required int tableNumber,
    required CafeTableStatus status,
    @JsonKey(name: 'created_at') required DateTime createdAt,
  }) = _CafeTableModel;

  factory CafeTableModel.fromJson(Map<String, dynamic> json) =>
      _$CafeTableModelFromJson(json);

  factory CafeTableModel.fromMap(Map<String, dynamic> row) {
    final id = row['id'];
    final tableNumber = row['table_number'];
    final status = row['status'];
    final createdAt = row['created_at'];
    if (id is! num ||
        tableNumber is! num ||
        status is! String ||
        createdAt is! String) {
      throw const FormatException('Invalid table returned by Supabase.');
    }

    return CafeTableModel.fromJson({
      ...row,
      'id': id.toInt(),
      'table_number': tableNumber.toInt(),
      'status': CafeTableStatus.fromDb(status).name,
    });
  }
}
