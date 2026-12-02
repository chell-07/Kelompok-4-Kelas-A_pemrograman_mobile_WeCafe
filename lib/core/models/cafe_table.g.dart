// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cafe_table.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CafeTable _$CafeTableFromJson(Map<String, dynamic> json) => _CafeTable(
  id: (json['id'] as num).toInt(),
  tableNumber: (json['table_number'] as num).toInt(),
  status: json['status'] as String? ?? 'available',
);

Map<String, dynamic> _$CafeTableToJson(_CafeTable instance) =>
    <String, dynamic>{
      'id': instance.id,
      'table_number': instance.tableNumber,
      'status': instance.status,
    };
