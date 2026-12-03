// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cafe_table_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CafeTableModel _$CafeTableModelFromJson(Map<String, dynamic> json) =>
    _CafeTableModel(
      id: (json['id'] as num).toInt(),
      tableNumber: (json['table_number'] as num).toInt(),
      status: $enumDecode(_$CafeTableStatusEnumMap, json['status']),
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$CafeTableModelToJson(_CafeTableModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'table_number': instance.tableNumber,
      'status': _$CafeTableStatusEnumMap[instance.status]!,
      'created_at': instance.createdAt.toIso8601String(),
    };

const _$CafeTableStatusEnumMap = {
  CafeTableStatus.available: 'available',
  CafeTableStatus.occupied: 'occupied',
};
