// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'staff_profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_StaffProfile _$StaffProfileFromJson(Map<String, dynamic> json) =>
    _StaffProfile(
      id: json['id'] as String,
      nama: json['nama'] as String,
      role:
          $enumDecodeNullable(
            _$StaffRoleEnumMap,
            json['role'],
            unknownValue: StaffRole.karyawan,
          ) ??
          StaffRole.karyawan,
    );

Map<String, dynamic> _$StaffProfileToJson(_StaffProfile instance) =>
    <String, dynamic>{
      'id': instance.id,
      'nama': instance.nama,
      'role': _$StaffRoleEnumMap[instance.role]!,
    };

const _$StaffRoleEnumMap = {
  StaffRole.dapur: 'dapur',
  StaffRole.kasir: 'kasir',
  StaffRole.manager: 'manager',
  StaffRole.karyawan: 'karyawan',
};
