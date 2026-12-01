// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'order_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$OrderModel {

 String get id;@JsonKey(name: 'table_id') int? get tableId;@JsonKey(name: 'total_price') int get totalPrice;@JsonKey(unknownEnumValue: OrderStatus.pending) OrderStatus get status;@JsonKey(name: 'created_at') DateTime get createdAt;@JsonKey(name: 'user_id') String? get userId;@JsonKey(name: 'payment_method') String get paymentMethod;@JsonKey(name: 'is_paid') bool get isPaid;@JsonKey(name: 'paid_at') DateTime? get paidAt;@JsonKey(name: 'kitchen_completed') bool get kitchenCompleted;@JsonKey(name: 'order_items') List<OrderItemModel> get items;
/// Create a copy of OrderModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderModelCopyWith<OrderModel> get copyWith => _$OrderModelCopyWithImpl<OrderModel>(this as OrderModel, _$identity);

  /// Serializes this OrderModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OrderModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.tableId, _this.tableId) || other.tableId == _this.tableId)&&(identical(other.totalPrice, _this.totalPrice) || other.totalPrice == _this.totalPrice)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.paymentMethod, _this.paymentMethod) || other.paymentMethod == _this.paymentMethod)&&(identical(other.isPaid, _this.isPaid) || other.isPaid == _this.isPaid)&&(identical(other.paidAt, _this.paidAt) || other.paidAt == _this.paidAt)&&(identical(other.kitchenCompleted, _this.kitchenCompleted) || other.kitchenCompleted == _this.kitchenCompleted)&&const DeepCollectionEquality().equals(other.items, _this.items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OrderModel;
  return Object.hash(runtimeType,_this.id,_this.tableId,_this.totalPrice,_this.status,_this.createdAt,_this.userId,_this.paymentMethod,_this.isPaid,_this.paidAt,_this.kitchenCompleted,const DeepCollectionEquality().hash(_this.items));
}

@override
String toString() {
  final _this = this as OrderModel;
  return 'OrderModel(id: ${_this.id}, tableId: ${_this.tableId}, totalPrice: ${_this.totalPrice}, status: ${_this.status}, createdAt: ${_this.createdAt}, userId: ${_this.userId}, paymentMethod: ${_this.paymentMethod}, isPaid: ${_this.isPaid}, paidAt: ${_this.paidAt}, kitchenCompleted: ${_this.kitchenCompleted}, items: ${_this.items})';
}


}

/// @nodoc
abstract mixin class $OrderModelCopyWith<$Res>  {
  factory $OrderModelCopyWith(OrderModel value, $Res Function(OrderModel) _then) = _$OrderModelCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'table_id') int? tableId,@JsonKey(name: 'total_price') int totalPrice,@JsonKey(unknownEnumValue: OrderStatus.pending) OrderStatus status,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'user_id') String? userId,@JsonKey(name: 'payment_method') String paymentMethod,@JsonKey(name: 'is_paid') bool isPaid,@JsonKey(name: 'paid_at') DateTime? paidAt,@JsonKey(name: 'kitchen_completed') bool kitchenCompleted,@JsonKey(name: 'order_items') List<OrderItemModel> items
});




}
/// @nodoc
class _$OrderModelCopyWithImpl<$Res>
    implements $OrderModelCopyWith<$Res> {
  _$OrderModelCopyWithImpl(this._self, this._then);

  final OrderModel _self;
  final $Res Function(OrderModel) _then;

/// Create a copy of OrderModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? tableId = freezed,Object? totalPrice = null,Object? status = null,Object? createdAt = null,Object? userId = freezed,Object? paymentMethod = null,Object? isPaid = null,Object? paidAt = freezed,Object? kitchenCompleted = null,Object? items = null,}) {
  return _then(OrderModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,tableId: freezed == tableId ? _self.tableId : tableId // ignore: cast_nullable_to_non_nullable
as int?,totalPrice: null == totalPrice ? _self.totalPrice : totalPrice // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OrderStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,paymentMethod: null == paymentMethod ? _self.paymentMethod : paymentMethod // ignore: cast_nullable_to_non_nullable
as String,isPaid: null == isPaid ? _self.isPaid : isPaid // ignore: cast_nullable_to_non_nullable
as bool,paidAt: freezed == paidAt ? _self.paidAt : paidAt // ignore: cast_nullable_to_non_nullable
as DateTime?,kitchenCompleted: null == kitchenCompleted ? _self.kitchenCompleted : kitchenCompleted // ignore: cast_nullable_to_non_nullable
as bool,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<OrderItemModel>,
  ));
}

}


/// Adds pattern-matching-related methods to [OrderModel].
extension OrderModelPatterns on OrderModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderModel value)  $default,){
final _that = this;
switch (_that) {
case _OrderModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderModel value)?  $default,){
final _that = this;
switch (_that) {
case _OrderModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'table_id')  int? tableId, @JsonKey(name: 'total_price')  int totalPrice, @JsonKey(unknownEnumValue: OrderStatus.pending)  OrderStatus status, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'user_id')  String? userId, @JsonKey(name: 'payment_method')  String paymentMethod, @JsonKey(name: 'is_paid')  bool isPaid, @JsonKey(name: 'paid_at')  DateTime? paidAt, @JsonKey(name: 'kitchen_completed')  bool kitchenCompleted, @JsonKey(name: 'order_items')  List<OrderItemModel> items)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderModel() when $default != null:
return $default(_that.id,_that.tableId,_that.totalPrice,_that.status,_that.createdAt,_that.userId,_that.paymentMethod,_that.isPaid,_that.paidAt,_that.kitchenCompleted,_that.items);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'table_id')  int? tableId, @JsonKey(name: 'total_price')  int totalPrice, @JsonKey(unknownEnumValue: OrderStatus.pending)  OrderStatus status, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'user_id')  String? userId, @JsonKey(name: 'payment_method')  String paymentMethod, @JsonKey(name: 'is_paid')  bool isPaid, @JsonKey(name: 'paid_at')  DateTime? paidAt, @JsonKey(name: 'kitchen_completed')  bool kitchenCompleted, @JsonKey(name: 'order_items')  List<OrderItemModel> items)  $default,) {final _that = this;
switch (_that) {
case _OrderModel():
return $default(_that.id,_that.tableId,_that.totalPrice,_that.status,_that.createdAt,_that.userId,_that.paymentMethod,_that.isPaid,_that.paidAt,_that.kitchenCompleted,_that.items);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'table_id')  int? tableId, @JsonKey(name: 'total_price')  int totalPrice, @JsonKey(unknownEnumValue: OrderStatus.pending)  OrderStatus status, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'user_id')  String? userId, @JsonKey(name: 'payment_method')  String paymentMethod, @JsonKey(name: 'is_paid')  bool isPaid, @JsonKey(name: 'paid_at')  DateTime? paidAt, @JsonKey(name: 'kitchen_completed')  bool kitchenCompleted, @JsonKey(name: 'order_items')  List<OrderItemModel> items)?  $default,) {final _that = this;
switch (_that) {
case _OrderModel() when $default != null:
return $default(_that.id,_that.tableId,_that.totalPrice,_that.status,_that.createdAt,_that.userId,_that.paymentMethod,_that.isPaid,_that.paidAt,_that.kitchenCompleted,_that.items);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OrderModel extends OrderModel {
  const _OrderModel({required this.id, @JsonKey(name: 'table_id') this.tableId, @JsonKey(name: 'total_price') required this.totalPrice, @JsonKey(unknownEnumValue: OrderStatus.pending) this.status = OrderStatus.pending, @JsonKey(name: 'created_at') required this.createdAt, @JsonKey(name: 'user_id') this.userId, @JsonKey(name: 'payment_method') this.paymentMethod = 'Qris', @JsonKey(name: 'is_paid') this.isPaid = false, @JsonKey(name: 'paid_at') this.paidAt, @JsonKey(name: 'kitchen_completed') this.kitchenCompleted = false, @JsonKey(name: 'order_items')  List<OrderItemModel> items = const <OrderItemModel>[]}): _items = items,super._();
  factory _OrderModel.fromJson(Map<String, dynamic> json) => _$OrderModelFromJson(json);

@override final  String id;
@override@JsonKey(name: 'table_id') final  int? tableId;
@override@JsonKey(name: 'total_price') final  int totalPrice;
@override@JsonKey(unknownEnumValue: OrderStatus.pending) final  OrderStatus status;
@override@JsonKey(name: 'created_at') final  DateTime createdAt;
@override@JsonKey(name: 'user_id') final  String? userId;
@override@JsonKey(name: 'payment_method') final  String paymentMethod;
@override@JsonKey(name: 'is_paid') final  bool isPaid;
@override@JsonKey(name: 'paid_at') final  DateTime? paidAt;
@override@JsonKey(name: 'kitchen_completed') final  bool kitchenCompleted;
 final  List<OrderItemModel> _items;
@override@JsonKey(name: 'order_items') List<OrderItemModel> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of OrderModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderModelCopyWith<_OrderModel> get copyWith => __$OrderModelCopyWithImpl<_OrderModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderModel&&(identical(other.id, id) || other.id == id)&&(identical(other.tableId, tableId) || other.tableId == tableId)&&(identical(other.totalPrice, totalPrice) || other.totalPrice == totalPrice)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.paymentMethod, paymentMethod) || other.paymentMethod == paymentMethod)&&(identical(other.isPaid, isPaid) || other.isPaid == isPaid)&&(identical(other.paidAt, paidAt) || other.paidAt == paidAt)&&(identical(other.kitchenCompleted, kitchenCompleted) || other.kitchenCompleted == kitchenCompleted)&&const DeepCollectionEquality().equals(other.items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,tableId,totalPrice,status,createdAt,userId,paymentMethod,isPaid,paidAt,kitchenCompleted,const DeepCollectionEquality().hash(_items));
}

@override
String toString() {
    return 'OrderModel(id: $id, tableId: $tableId, totalPrice: $totalPrice, status: $status, createdAt: $createdAt, userId: $userId, paymentMethod: $paymentMethod, isPaid: $isPaid, paidAt: $paidAt, kitchenCompleted: $kitchenCompleted, items: $items)';
}


}

/// @nodoc
abstract mixin class _$OrderModelCopyWith<$Res> implements $OrderModelCopyWith<$Res> {
  factory _$OrderModelCopyWith(_OrderModel value, $Res Function(_OrderModel) _then) = __$OrderModelCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'table_id') int? tableId,@JsonKey(name: 'total_price') int totalPrice,@JsonKey(unknownEnumValue: OrderStatus.pending) OrderStatus status,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'user_id') String? userId,@JsonKey(name: 'payment_method') String paymentMethod,@JsonKey(name: 'is_paid') bool isPaid,@JsonKey(name: 'paid_at') DateTime? paidAt,@JsonKey(name: 'kitchen_completed') bool kitchenCompleted,@JsonKey(name: 'order_items') List<OrderItemModel> items
});




}
/// @nodoc
class __$OrderModelCopyWithImpl<$Res>
    implements _$OrderModelCopyWith<$Res> {
  __$OrderModelCopyWithImpl(this._self, this._then);

  final _OrderModel _self;
  final $Res Function(_OrderModel) _then;

/// Create a copy of OrderModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? tableId = freezed,Object? totalPrice = null,Object? status = null,Object? createdAt = null,Object? userId = freezed,Object? paymentMethod = null,Object? isPaid = null,Object? paidAt = freezed,Object? kitchenCompleted = null,Object? items = null,}) {
  return _then(_OrderModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,tableId: freezed == tableId ? _self.tableId : tableId // ignore: cast_nullable_to_non_nullable
as int?,totalPrice: null == totalPrice ? _self.totalPrice : totalPrice // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OrderStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,paymentMethod: null == paymentMethod ? _self.paymentMethod : paymentMethod // ignore: cast_nullable_to_non_nullable
as String,isPaid: null == isPaid ? _self.isPaid : isPaid // ignore: cast_nullable_to_non_nullable
as bool,paidAt: freezed == paidAt ? _self.paidAt : paidAt // ignore: cast_nullable_to_non_nullable
as DateTime?,kitchenCompleted: null == kitchenCompleted ? _self.kitchenCompleted : kitchenCompleted // ignore: cast_nullable_to_non_nullable
as bool,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<OrderItemModel>,
  ));
}


}

// dart format on
