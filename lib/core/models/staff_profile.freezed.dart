// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'staff_profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StaffProfile {

 String get id; String get nama;@JsonKey(unknownEnumValue: StaffRole.karyawan) StaffRole get role;
/// Create a copy of StaffProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StaffProfileCopyWith<StaffProfile> get copyWith => _$StaffProfileCopyWithImpl<StaffProfile>(this as StaffProfile, _$identity);

  /// Serializes this StaffProfile to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as StaffProfile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StaffProfile&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.nama, _this.nama) || other.nama == _this.nama)&&(identical(other.role, _this.role) || other.role == _this.role));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StaffProfile;
  return Object.hash(runtimeType,_this.id,_this.nama,_this.role);
}

@override
String toString() {
  final _this = this as StaffProfile;
  return 'StaffProfile(id: ${_this.id}, nama: ${_this.nama}, role: ${_this.role})';
}


}

/// @nodoc
abstract mixin class $StaffProfileCopyWith<$Res>  {
  factory $StaffProfileCopyWith(StaffProfile value, $Res Function(StaffProfile) _then) = _$StaffProfileCopyWithImpl;
@useResult
$Res call({
 String id, String nama,@JsonKey(unknownEnumValue: StaffRole.karyawan) StaffRole role
});




}
/// @nodoc
class _$StaffProfileCopyWithImpl<$Res>
    implements $StaffProfileCopyWith<$Res> {
  _$StaffProfileCopyWithImpl(this._self, this._then);

  final StaffProfile _self;
  final $Res Function(StaffProfile) _then;

/// Create a copy of StaffProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? nama = null,Object? role = null,}) {
  return _then(StaffProfile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,nama: null == nama ? _self.nama : nama // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as StaffRole,
  ));
}

}


/// Adds pattern-matching-related methods to [StaffProfile].
extension StaffProfilePatterns on StaffProfile {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StaffProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StaffProfile() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StaffProfile value)  $default,){
final _that = this;
switch (_that) {
case _StaffProfile():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StaffProfile value)?  $default,){
final _that = this;
switch (_that) {
case _StaffProfile() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String nama, @JsonKey(unknownEnumValue: StaffRole.karyawan)  StaffRole role)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StaffProfile() when $default != null:
return $default(_that.id,_that.nama,_that.role);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String nama, @JsonKey(unknownEnumValue: StaffRole.karyawan)  StaffRole role)  $default,) {final _that = this;
switch (_that) {
case _StaffProfile():
return $default(_that.id,_that.nama,_that.role);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String nama, @JsonKey(unknownEnumValue: StaffRole.karyawan)  StaffRole role)?  $default,) {final _that = this;
switch (_that) {
case _StaffProfile() when $default != null:
return $default(_that.id,_that.nama,_that.role);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StaffProfile extends StaffProfile {
  const _StaffProfile({required this.id, required this.nama, @JsonKey(unknownEnumValue: StaffRole.karyawan) this.role = StaffRole.karyawan}): super._();
  factory _StaffProfile.fromJson(Map<String, dynamic> json) => _$StaffProfileFromJson(json);

@override final  String id;
@override final  String nama;
@override@JsonKey(unknownEnumValue: StaffRole.karyawan) final  StaffRole role;

/// Create a copy of StaffProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StaffProfileCopyWith<_StaffProfile> get copyWith => __$StaffProfileCopyWithImpl<_StaffProfile>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StaffProfileToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StaffProfile&&(identical(other.id, id) || other.id == id)&&(identical(other.nama, nama) || other.nama == nama)&&(identical(other.role, role) || other.role == role));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,nama,role);
}

@override
String toString() {
    return 'StaffProfile(id: $id, nama: $nama, role: $role)';
}


}

/// @nodoc
abstract mixin class _$StaffProfileCopyWith<$Res> implements $StaffProfileCopyWith<$Res> {
  factory _$StaffProfileCopyWith(_StaffProfile value, $Res Function(_StaffProfile) _then) = __$StaffProfileCopyWithImpl;
@override @useResult
$Res call({
 String id, String nama,@JsonKey(unknownEnumValue: StaffRole.karyawan) StaffRole role
});




}
/// @nodoc
class __$StaffProfileCopyWithImpl<$Res>
    implements _$StaffProfileCopyWith<$Res> {
  __$StaffProfileCopyWithImpl(this._self, this._then);

  final _StaffProfile _self;
  final $Res Function(_StaffProfile) _then;

/// Create a copy of StaffProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? nama = null,Object? role = null,}) {
  return _then(_StaffProfile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,nama: null == nama ? _self.nama : nama // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as StaffRole,
  ));
}


}

// dart format on
