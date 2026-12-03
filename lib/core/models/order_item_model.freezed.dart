// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'order_item_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$OrderItemModel {

 String get id;@JsonKey(name: 'order_id') String? get orderId;@JsonKey(name: 'menu_id') String get menuId; int get quantity; String? get notes;@JsonKey(name: 'is_kitchen_done') bool get isKitchenDone;@JsonKey(name: 'menus') OrderMenuDetails? get menu;
/// Create a copy of OrderItemModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderItemModelCopyWith<OrderItemModel> get copyWith => _$OrderItemModelCopyWithImpl<OrderItemModel>(this as OrderItemModel, _$identity);

  /// Serializes this OrderItemModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OrderItemModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderItemModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.orderId, _this.orderId) || other.orderId == _this.orderId)&&(identical(other.menuId, _this.menuId) || other.menuId == _this.menuId)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.isKitchenDone, _this.isKitchenDone) || other.isKitchenDone == _this.isKitchenDone)&&(identical(other.menu, _this.menu) || other.menu == _this.menu));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OrderItemModel;
  return Object.hash(runtimeType,_this.id,_this.orderId,_this.menuId,_this.quantity,_this.notes,_this.isKitchenDone,_this.menu);
}

@override
String toString() {
  final _this = this as OrderItemModel;
  return 'OrderItemModel(id: ${_this.id}, orderId: ${_this.orderId}, menuId: ${_this.menuId}, quantity: ${_this.quantity}, notes: ${_this.notes}, isKitchenDone: ${_this.isKitchenDone}, menu: ${_this.menu})';
}


}

/// @nodoc
abstract mixin class $OrderItemModelCopyWith<$Res>  {
  factory $OrderItemModelCopyWith(OrderItemModel value, $Res Function(OrderItemModel) _then) = _$OrderItemModelCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'order_id') String? orderId,@JsonKey(name: 'menu_id') String menuId, int quantity, String? notes,@JsonKey(name: 'is_kitchen_done') bool isKitchenDone,@JsonKey(name: 'menus') OrderMenuDetails? menu
});




}
/// @nodoc
class _$OrderItemModelCopyWithImpl<$Res>
    implements $OrderItemModelCopyWith<$Res> {
  _$OrderItemModelCopyWithImpl(this._self, this._then);

  final OrderItemModel _self;
  final $Res Function(OrderItemModel) _then;

/// Create a copy of OrderItemModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? orderId = freezed,Object? menuId = null,Object? quantity = null,Object? notes = freezed,Object? isKitchenDone = null,Object? menu = freezed,}) {
  return _then(OrderItemModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,orderId: freezed == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String?,menuId: null == menuId ? _self.menuId : menuId // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,isKitchenDone: null == isKitchenDone ? _self.isKitchenDone : isKitchenDone // ignore: cast_nullable_to_non_nullable
as bool,menu: freezed == menu ? _self.menu : menu // ignore: cast_nullable_to_non_nullable
as OrderMenuDetails?,
  ));
}

}


/// Adds pattern-matching-related methods to [OrderItemModel].
extension OrderItemModelPatterns on OrderItemModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderItemModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderItemModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderItemModel value)  $default,){
final _that = this;
switch (_that) {
case _OrderItemModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderItemModel value)?  $default,){
final _that = this;
switch (_that) {
case _OrderItemModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'order_id')  String? orderId, @JsonKey(name: 'menu_id')  String menuId,  int quantity,  String? notes, @JsonKey(name: 'is_kitchen_done')  bool isKitchenDone, @JsonKey(name: 'menus')  OrderMenuDetails? menu)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderItemModel() when $default != null:
return $default(_that.id,_that.orderId,_that.menuId,_that.quantity,_that.notes,_that.isKitchenDone,_that.menu);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'order_id')  String? orderId, @JsonKey(name: 'menu_id')  String menuId,  int quantity,  String? notes, @JsonKey(name: 'is_kitchen_done')  bool isKitchenDone, @JsonKey(name: 'menus')  OrderMenuDetails? menu)  $default,) {final _that = this;
switch (_that) {
case _OrderItemModel():
return $default(_that.id,_that.orderId,_that.menuId,_that.quantity,_that.notes,_that.isKitchenDone,_that.menu);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'order_id')  String? orderId, @JsonKey(name: 'menu_id')  String menuId,  int quantity,  String? notes, @JsonKey(name: 'is_kitchen_done')  bool isKitchenDone, @JsonKey(name: 'menus')  OrderMenuDetails? menu)?  $default,) {final _that = this;
switch (_that) {
case _OrderItemModel() when $default != null:
return $default(_that.id,_that.orderId,_that.menuId,_that.quantity,_that.notes,_that.isKitchenDone,_that.menu);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OrderItemModel extends OrderItemModel {
  const _OrderItemModel({this.id = '', @JsonKey(name: 'order_id') this.orderId, @JsonKey(name: 'menu_id') required this.menuId, required this.quantity, this.notes, @JsonKey(name: 'is_kitchen_done') this.isKitchenDone = false, @JsonKey(name: 'menus') this.menu}): super._();
  factory _OrderItemModel.fromJson(Map<String, dynamic> json) => _$OrderItemModelFromJson(json);

@override@JsonKey() final  String id;
@override@JsonKey(name: 'order_id') final  String? orderId;
@override@JsonKey(name: 'menu_id') final  String menuId;
@override final  int quantity;
@override final  String? notes;
@override@JsonKey(name: 'is_kitchen_done') final  bool isKitchenDone;
@override@JsonKey(name: 'menus') final  OrderMenuDetails? menu;

/// Create a copy of OrderItemModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderItemModelCopyWith<_OrderItemModel> get copyWith => __$OrderItemModelCopyWithImpl<_OrderItemModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderItemModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderItemModel&&(identical(other.id, id) || other.id == id)&&(identical(other.orderId, orderId) || other.orderId == orderId)&&(identical(other.menuId, menuId) || other.menuId == menuId)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.isKitchenDone, isKitchenDone) || other.isKitchenDone == isKitchenDone)&&(identical(other.menu, menu) || other.menu == menu));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,orderId,menuId,quantity,notes,isKitchenDone,menu);
}

@override
String toString() {
    return 'OrderItemModel(id: $id, orderId: $orderId, menuId: $menuId, quantity: $quantity, notes: $notes, isKitchenDone: $isKitchenDone, menu: $menu)';
}


}

/// @nodoc
abstract mixin class _$OrderItemModelCopyWith<$Res> implements $OrderItemModelCopyWith<$Res> {
  factory _$OrderItemModelCopyWith(_OrderItemModel value, $Res Function(_OrderItemModel) _then) = __$OrderItemModelCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'order_id') String? orderId,@JsonKey(name: 'menu_id') String menuId, int quantity, String? notes,@JsonKey(name: 'is_kitchen_done') bool isKitchenDone,@JsonKey(name: 'menus') OrderMenuDetails? menu
});




}
/// @nodoc
class __$OrderItemModelCopyWithImpl<$Res>
    implements _$OrderItemModelCopyWith<$Res> {
  __$OrderItemModelCopyWithImpl(this._self, this._then);

  final _OrderItemModel _self;
  final $Res Function(_OrderItemModel) _then;

/// Create a copy of OrderItemModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? orderId = freezed,Object? menuId = null,Object? quantity = null,Object? notes = freezed,Object? isKitchenDone = null,Object? menu = freezed,}) {
  return _then(_OrderItemModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,orderId: freezed == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String?,menuId: null == menuId ? _self.menuId : menuId // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,isKitchenDone: null == isKitchenDone ? _self.isKitchenDone : isKitchenDone // ignore: cast_nullable_to_non_nullable
as bool,menu: freezed == menu ? _self.menu : menu // ignore: cast_nullable_to_non_nullable
as OrderMenuDetails?,
  ));
}


}

// dart format on
