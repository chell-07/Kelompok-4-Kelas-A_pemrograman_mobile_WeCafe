// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cafe_table.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CafeTable {

 int get id;@JsonKey(name: 'table_number') int get tableNumber; String get status;
/// Create a copy of CafeTable
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CafeTableCopyWith<CafeTable> get copyWith => _$CafeTableCopyWithImpl<CafeTable>(this as CafeTable, _$identity);

  /// Serializes this CafeTable to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CafeTable;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CafeTable&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.tableNumber, _this.tableNumber) || other.tableNumber == _this.tableNumber)&&(identical(other.status, _this.status) || other.status == _this.status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CafeTable;
  return Object.hash(runtimeType,_this.id,_this.tableNumber,_this.status);
}

@override
String toString() {
  final _this = this as CafeTable;
  return 'CafeTable(id: ${_this.id}, tableNumber: ${_this.tableNumber}, status: ${_this.status})';
}


}

/// @nodoc
abstract mixin class $CafeTableCopyWith<$Res>  {
  factory $CafeTableCopyWith(CafeTable value, $Res Function(CafeTable) _then) = _$CafeTableCopyWithImpl;
@useResult
$Res call({
 int id,@JsonKey(name: 'table_number') int tableNumber, String status
});




}
/// @nodoc
class _$CafeTableCopyWithImpl<$Res>
    implements $CafeTableCopyWith<$Res> {
  _$CafeTableCopyWithImpl(this._self, this._then);

  final CafeTable _self;
  final $Res Function(CafeTable) _then;

/// Create a copy of CafeTable
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? tableNumber = null,Object? status = null,}) {
  return _then(CafeTable(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,tableNumber: null == tableNumber ? _self.tableNumber : tableNumber // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [CafeTable].
extension CafeTablePatterns on CafeTable {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CafeTable value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CafeTable() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CafeTable value)  $default,){
final _that = this;
switch (_that) {
case _CafeTable():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CafeTable value)?  $default,){
final _that = this;
switch (_that) {
case _CafeTable() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id, @JsonKey(name: 'table_number')  int tableNumber,  String status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CafeTable() when $default != null:
return $default(_that.id,_that.tableNumber,_that.status);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id, @JsonKey(name: 'table_number')  int tableNumber,  String status)  $default,) {final _that = this;
switch (_that) {
case _CafeTable():
return $default(_that.id,_that.tableNumber,_that.status);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id, @JsonKey(name: 'table_number')  int tableNumber,  String status)?  $default,) {final _that = this;
switch (_that) {
case _CafeTable() when $default != null:
return $default(_that.id,_that.tableNumber,_that.status);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CafeTable implements CafeTable {
  const _CafeTable({required this.id, @JsonKey(name: 'table_number') required this.tableNumber, this.status = 'available'});
  factory _CafeTable.fromJson(Map<String, dynamic> json) => _$CafeTableFromJson(json);

@override final  int id;
@override@JsonKey(name: 'table_number') final  int tableNumber;
@override@JsonKey() final  String status;

/// Create a copy of CafeTable
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CafeTableCopyWith<_CafeTable> get copyWith => __$CafeTableCopyWithImpl<_CafeTable>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CafeTableToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CafeTable&&(identical(other.id, id) || other.id == id)&&(identical(other.tableNumber, tableNumber) || other.tableNumber == tableNumber)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,tableNumber,status);
}

@override
String toString() {
    return 'CafeTable(id: $id, tableNumber: $tableNumber, status: $status)';
}


}

/// @nodoc
abstract mixin class _$CafeTableCopyWith<$Res> implements $CafeTableCopyWith<$Res> {
  factory _$CafeTableCopyWith(_CafeTable value, $Res Function(_CafeTable) _then) = __$CafeTableCopyWithImpl;
@override @useResult
$Res call({
 int id,@JsonKey(name: 'table_number') int tableNumber, String status
});




}
/// @nodoc
class __$CafeTableCopyWithImpl<$Res>
    implements _$CafeTableCopyWith<$Res> {
  __$CafeTableCopyWithImpl(this._self, this._then);

  final _CafeTable _self;
  final $Res Function(_CafeTable) _then;

/// Create a copy of CafeTable
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? tableNumber = null,Object? status = null,}) {
  return _then(_CafeTable(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,tableNumber: null == tableNumber ? _self.tableNumber : tableNumber // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
