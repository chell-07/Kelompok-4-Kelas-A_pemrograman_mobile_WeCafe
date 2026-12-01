import 'package:freezed_annotation/freezed_annotation.dart';

part 'cafe_table.freezed.dart';
part 'cafe_table.g.dart';

/// Represents a physical dining table registered in `public.tables`.
@freezed
abstract class CafeTable with _$CafeTable {
  const factory CafeTable({
    required int id,
    @JsonKey(name: 'table_number') required int tableNumber,
    @Default('available') String status,
  }) = _CafeTable;

  factory CafeTable.fromJson(Map<String, dynamic> json) =>
      _$CafeTableFromJson(json);
}
