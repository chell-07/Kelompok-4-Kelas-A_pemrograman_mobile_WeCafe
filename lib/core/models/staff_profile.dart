import 'package:freezed_annotation/freezed_annotation.dart';

part 'staff_profile.freezed.dart';
part 'staff_profile.g.dart';

/// Staff role enum corresponding to `public.user_role` in Supabase.
@JsonEnum()
enum StaffRole {
  dapur('Staf Dapur'),
  kasir('Kasir'),
  manager('Manager'),
  karyawan('Karyawan');

  const StaffRole(this.label);

  /// Human-readable Indonesian role label.
  final String label;

  /// Whether this role can access Kitchen Mode (`/dapur`).
  bool get canAccessKitchen =>
      this == StaffRole.dapur ||
      this == StaffRole.karyawan ||
      this == StaffRole.manager;

  /// Whether this role can access Cashier Mode (`/kasir`).
  bool get canAccessCashier =>
      this == StaffRole.kasir || this == StaffRole.manager;

  /// Whether this role has full manager privileges.
  bool get isManager => this == StaffRole.manager;
}

/// Authenticated staff member profile fetched from `public.karyawan`.
@freezed
abstract class StaffProfile with _$StaffProfile {
  const StaffProfile._();

  const factory StaffProfile({
    required String id,
    required String nama,
    @JsonKey(unknownEnumValue: StaffRole.karyawan)
    @Default(StaffRole.karyawan)
    StaffRole role,
  }) = _StaffProfile;

  bool get canAccessKitchen => role.canAccessKitchen;
  bool get canAccessCashier => role.canAccessCashier;
  bool get isManager => role.isManager;

  factory StaffProfile.fromJson(Map<String, dynamic> json) =>
      _$StaffProfileFromJson(json);
}
