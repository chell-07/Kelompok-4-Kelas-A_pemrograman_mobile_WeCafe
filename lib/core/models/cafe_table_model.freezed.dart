// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cafe_table_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CafeTableModel {

 int get id;@JsonKey(name: 'table_number') int get tableNumber; CafeTableStatus get status;@JsonKey(name: 'created_at') DateTime get createdAt;
/// Create a copy of CafeTableModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CafeTableModelCopyWith<CafeTableModel> get copyWith => _$CafeTableModelCopyWithImpl<CafeTableModel>(this as CafeTableModel, _$identity);

  /// Serializes this CafeTableModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CafeTableModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CafeTableModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.tableNumber, _this.tableNumber) || other.tableNumber == _this.tableNumber)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CafeTableModel;
  return Object.hash(runtimeType,_this.id,_this.tableNumber,_this.status,_this.createdAt);
}

@override
String toString() {
  final _this = this as CafeTableModel;
  return 'CafeTableModel(id: ${_this.id}, tableNumber: ${_this.tableNumber}, status: ${_this.status}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $CafeTableModelCopyWith<$Res>  {
  factory $CafeTableModelCopyWith(CafeTableModel value, $Res Function(CafeTableModel) _then) = _$CafeTableModelCopyWithImpl;
@useResult
$Res call({
 int id,@JsonKey(name: 'table_number') int tableNumber, CafeTableStatus status,@JsonKey(name: 'created_at') DateTime createdAt
});




}
/// @nodoc
class _$CafeTableModelCopyWithImpl<$Res>
    implements $CafeTableModelCopyWith<$Res> {
  _$CafeTableModelCopyWithImpl(this._self, this._then);

  final CafeTableModel _self;
  final $Res Function(CafeTableModel) _then;

/// Create a copy of CafeTableModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? tableNumber = null,Object? status = null,Object? createdAt = null,}) {
  return _then(CafeTableModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,tableNumber: null == tableNumber ? _self.tableNumber : tableNumber // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CafeTableStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [CafeTableModel].
extension CafeTableModelPatterns on CafeTableModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CafeTableModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CafeTableModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CafeTableModel value)  $default,){
final _that = this;
switch (_that) {
case _CafeTableModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CafeTableModel value)?  $default,){
final _that = this;
switch (_that) {
case _CafeTableModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id, @JsonKey(name: 'table_number')  int tableNumber,  CafeTableStatus status, @JsonKey(name: 'created_at')  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CafeTableModel() when $default != null:
return $default(_that.id,_that.tableNumber,_that.status,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id, @JsonKey(name: 'table_number')  int tableNumber,  CafeTableStatus status, @JsonKey(name: 'created_at')  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _CafeTableModel():
return $default(_that.id,_that.tableNumber,_that.status,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id, @JsonKey(name: 'table_number')  int tableNumber,  CafeTableStatus status, @JsonKey(name: 'created_at')  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _CafeTableModel() when $default != null:
return $default(_that.id,_that.tableNumber,_that.status,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CafeTableModel implements CafeTableModel {
  const _CafeTableModel({required this.id, @JsonKey(name: 'table_number') required this.tableNumber, required this.status, @JsonKey(name: 'created_at') required this.createdAt});
  factory _CafeTableModel.fromJson(Map<String, dynamic> json) => _$CafeTableModelFromJson(json);

@override final  int id;
@override@JsonKey(name: 'table_number') final  int tableNumber;
@override final  CafeTableStatus status;
@override@JsonKey(name: 'created_at') final  DateTime createdAt;

/// Create a copy of CafeTableModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CafeTableModelCopyWith<_CafeTableModel> get copyWith => __$CafeTableModelCopyWithImpl<_CafeTableModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CafeTableModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CafeTableModel&&(identical(other.id, id) || other.id == id)&&(identical(other.tableNumber, tableNumber) || other.tableNumber == tableNumber)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,tableNumber,status,createdAt);
}

@override
String toString() {
    return 'CafeTableModel(id: $id, tableNumber: $tableNumber, status: $status, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$CafeTableModelCopyWith<$Res> implements $CafeTableModelCopyWith<$Res> {
  factory _$CafeTableModelCopyWith(_CafeTableModel value, $Res Function(_CafeTableModel) _then) = __$CafeTableModelCopyWithImpl;
@override @useResult
$Res call({
 int id,@JsonKey(name: 'table_number') int tableNumber, CafeTableStatus status,@JsonKey(name: 'created_at') DateTime createdAt
});




}
/// @nodoc
class __$CafeTableModelCopyWithImpl<$Res>
    implements _$CafeTableModelCopyWith<$Res> {
  __$CafeTableModelCopyWithImpl(this._self, this._then);

  final _CafeTableModel _self;
  final $Res Function(_CafeTableModel) _then;

/// Create a copy of CafeTableModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? tableNumber = null,Object? status = null,Object? createdAt = null,}) {
  return _then(_CafeTableModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,tableNumber: null == tableNumber ? _self.tableNumber : tableNumber // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CafeTableStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
