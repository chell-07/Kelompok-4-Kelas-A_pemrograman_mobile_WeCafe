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
mixin _$OrderMenuSnippet {

 String get name; int get price;
/// Create a copy of OrderMenuSnippet
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderMenuSnippetCopyWith<OrderMenuSnippet> get copyWith => _$OrderMenuSnippetCopyWithImpl<OrderMenuSnippet>(this as OrderMenuSnippet, _$identity);

  /// Serializes this OrderMenuSnippet to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OrderMenuSnippet;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderMenuSnippet&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.price, _this.price) || other.price == _this.price));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OrderMenuSnippet;
  return Object.hash(runtimeType,_this.name,_this.price);
}

@override
String toString() {
  final _this = this as OrderMenuSnippet;
  return 'OrderMenuSnippet(name: ${_this.name}, price: ${_this.price})';
}


}

/// @nodoc
abstract mixin class $OrderMenuSnippetCopyWith<$Res>  {
  factory $OrderMenuSnippetCopyWith(OrderMenuSnippet value, $Res Function(OrderMenuSnippet) _then) = _$OrderMenuSnippetCopyWithImpl;
@useResult
$Res call({
 String name, int price
});




}
/// @nodoc
class _$OrderMenuSnippetCopyWithImpl<$Res>
    implements $OrderMenuSnippetCopyWith<$Res> {
  _$OrderMenuSnippetCopyWithImpl(this._self, this._then);

  final OrderMenuSnippet _self;
  final $Res Function(OrderMenuSnippet) _then;

/// Create a copy of OrderMenuSnippet
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? price = null,}) {
  return _then(OrderMenuSnippet(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [OrderMenuSnippet].
extension OrderMenuSnippetPatterns on OrderMenuSnippet {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderMenuSnippet value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderMenuSnippet() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderMenuSnippet value)  $default,){
final _that = this;
switch (_that) {
case _OrderMenuSnippet():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderMenuSnippet value)?  $default,){
final _that = this;
switch (_that) {
case _OrderMenuSnippet() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  int price)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderMenuSnippet() when $default != null:
return $default(_that.name,_that.price);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  int price)  $default,) {final _that = this;
switch (_that) {
case _OrderMenuSnippet():
return $default(_that.name,_that.price);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  int price)?  $default,) {final _that = this;
switch (_that) {
case _OrderMenuSnippet() when $default != null:
return $default(_that.name,_that.price);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OrderMenuSnippet implements OrderMenuSnippet {
  const _OrderMenuSnippet({required this.name, this.price = 0});
  factory _OrderMenuSnippet.fromJson(Map<String, dynamic> json) => _$OrderMenuSnippetFromJson(json);

@override final  String name;
@override@JsonKey() final  int price;

/// Create a copy of OrderMenuSnippet
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderMenuSnippetCopyWith<_OrderMenuSnippet> get copyWith => __$OrderMenuSnippetCopyWithImpl<_OrderMenuSnippet>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderMenuSnippetToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderMenuSnippet&&(identical(other.name, name) || other.name == name)&&(identical(other.price, price) || other.price == price));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,price);
}

@override
String toString() {
    return 'OrderMenuSnippet(name: $name, price: $price)';
}


}

/// @nodoc
abstract mixin class _$OrderMenuSnippetCopyWith<$Res> implements $OrderMenuSnippetCopyWith<$Res> {
  factory _$OrderMenuSnippetCopyWith(_OrderMenuSnippet value, $Res Function(_OrderMenuSnippet) _then) = __$OrderMenuSnippetCopyWithImpl;
@override @useResult
$Res call({
 String name, int price
});




}
/// @nodoc
class __$OrderMenuSnippetCopyWithImpl<$Res>
    implements _$OrderMenuSnippetCopyWith<$Res> {
  __$OrderMenuSnippetCopyWithImpl(this._self, this._then);

  final _OrderMenuSnippet _self;
  final $Res Function(_OrderMenuSnippet) _then;

/// Create a copy of OrderMenuSnippet
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? price = null,}) {
  return _then(_OrderMenuSnippet(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$OrderItemModel {

 String get id;@JsonKey(name: 'order_id') String get orderId;@JsonKey(name: 'menu_id') String get menuId; int get quantity; String? get notes;@JsonKey(name: 'is_kitchen_done') bool get isKitchenDone;@JsonKey(name: 'menus') OrderMenuSnippet? get menu;@JsonKey(name: 'created_at') DateTime? get createdAt;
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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderItemModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.orderId, _this.orderId) || other.orderId == _this.orderId)&&(identical(other.menuId, _this.menuId) || other.menuId == _this.menuId)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.isKitchenDone, _this.isKitchenDone) || other.isKitchenDone == _this.isKitchenDone)&&(identical(other.menu, _this.menu) || other.menu == _this.menu)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OrderItemModel;
  return Object.hash(runtimeType,_this.id,_this.orderId,_this.menuId,_this.quantity,_this.notes,_this.isKitchenDone,_this.menu,_this.createdAt);
}

@override
String toString() {
  final _this = this as OrderItemModel;
  return 'OrderItemModel(id: ${_this.id}, orderId: ${_this.orderId}, menuId: ${_this.menuId}, quantity: ${_this.quantity}, notes: ${_this.notes}, isKitchenDone: ${_this.isKitchenDone}, menu: ${_this.menu}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $OrderItemModelCopyWith<$Res>  {
  factory $OrderItemModelCopyWith(OrderItemModel value, $Res Function(OrderItemModel) _then) = _$OrderItemModelCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'order_id') String orderId,@JsonKey(name: 'menu_id') String menuId, int quantity, String? notes,@JsonKey(name: 'is_kitchen_done') bool isKitchenDone,@JsonKey(name: 'menus') OrderMenuSnippet? menu,@JsonKey(name: 'created_at') DateTime? createdAt
});


$OrderMenuSnippetCopyWith<$Res>? get menu;

}
/// @nodoc
class _$OrderItemModelCopyWithImpl<$Res>
    implements $OrderItemModelCopyWith<$Res> {
  _$OrderItemModelCopyWithImpl(this._self, this._then);

  final OrderItemModel _self;
  final $Res Function(OrderItemModel) _then;

/// Create a copy of OrderItemModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? orderId = null,Object? menuId = null,Object? quantity = null,Object? notes = freezed,Object? isKitchenDone = null,Object? menu = freezed,Object? createdAt = freezed,}) {
  return _then(OrderItemModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String,menuId: null == menuId ? _self.menuId : menuId // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,isKitchenDone: null == isKitchenDone ? _self.isKitchenDone : isKitchenDone // ignore: cast_nullable_to_non_nullable
as bool,menu: freezed == menu ? _self.menu : menu // ignore: cast_nullable_to_non_nullable
as OrderMenuSnippet?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of OrderItemModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderMenuSnippetCopyWith<$Res>? get menu {
    if (_self.menu == null) {
    return null;
  }

  return $OrderMenuSnippetCopyWith<$Res>(_self.menu!, (value) {
    return _then(_self.copyWith(menu: value));
  });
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'order_id')  String orderId, @JsonKey(name: 'menu_id')  String menuId,  int quantity,  String? notes, @JsonKey(name: 'is_kitchen_done')  bool isKitchenDone, @JsonKey(name: 'menus')  OrderMenuSnippet? menu, @JsonKey(name: 'created_at')  DateTime? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderItemModel() when $default != null:
return $default(_that.id,_that.orderId,_that.menuId,_that.quantity,_that.notes,_that.isKitchenDone,_that.menu,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'order_id')  String orderId, @JsonKey(name: 'menu_id')  String menuId,  int quantity,  String? notes, @JsonKey(name: 'is_kitchen_done')  bool isKitchenDone, @JsonKey(name: 'menus')  OrderMenuSnippet? menu, @JsonKey(name: 'created_at')  DateTime? createdAt)  $default,) {final _that = this;
switch (_that) {
case _OrderItemModel():
return $default(_that.id,_that.orderId,_that.menuId,_that.quantity,_that.notes,_that.isKitchenDone,_that.menu,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'order_id')  String orderId, @JsonKey(name: 'menu_id')  String menuId,  int quantity,  String? notes, @JsonKey(name: 'is_kitchen_done')  bool isKitchenDone, @JsonKey(name: 'menus')  OrderMenuSnippet? menu, @JsonKey(name: 'created_at')  DateTime? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _OrderItemModel() when $default != null:
return $default(_that.id,_that.orderId,_that.menuId,_that.quantity,_that.notes,_that.isKitchenDone,_that.menu,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OrderItemModel implements OrderItemModel {
  const _OrderItemModel({required this.id, @JsonKey(name: 'order_id') required this.orderId, @JsonKey(name: 'menu_id') required this.menuId, required this.quantity, this.notes, @JsonKey(name: 'is_kitchen_done') this.isKitchenDone = false, @JsonKey(name: 'menus') this.menu, @JsonKey(name: 'created_at') this.createdAt});
  factory _OrderItemModel.fromJson(Map<String, dynamic> json) => _$OrderItemModelFromJson(json);

@override final  String id;
@override@JsonKey(name: 'order_id') final  String orderId;
@override@JsonKey(name: 'menu_id') final  String menuId;
@override final  int quantity;
@override final  String? notes;
@override@JsonKey(name: 'is_kitchen_done') final  bool isKitchenDone;
@override@JsonKey(name: 'menus') final  OrderMenuSnippet? menu;
@override@JsonKey(name: 'created_at') final  DateTime? createdAt;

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
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderItemModel&&(identical(other.id, id) || other.id == id)&&(identical(other.orderId, orderId) || other.orderId == orderId)&&(identical(other.menuId, menuId) || other.menuId == menuId)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.isKitchenDone, isKitchenDone) || other.isKitchenDone == isKitchenDone)&&(identical(other.menu, menu) || other.menu == menu)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,orderId,menuId,quantity,notes,isKitchenDone,menu,createdAt);
}

@override
String toString() {
    return 'OrderItemModel(id: $id, orderId: $orderId, menuId: $menuId, quantity: $quantity, notes: $notes, isKitchenDone: $isKitchenDone, menu: $menu, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$OrderItemModelCopyWith<$Res> implements $OrderItemModelCopyWith<$Res> {
  factory _$OrderItemModelCopyWith(_OrderItemModel value, $Res Function(_OrderItemModel) _then) = __$OrderItemModelCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'order_id') String orderId,@JsonKey(name: 'menu_id') String menuId, int quantity, String? notes,@JsonKey(name: 'is_kitchen_done') bool isKitchenDone,@JsonKey(name: 'menus') OrderMenuSnippet? menu,@JsonKey(name: 'created_at') DateTime? createdAt
});


@override $OrderMenuSnippetCopyWith<$Res>? get menu;

}
/// @nodoc
class __$OrderItemModelCopyWithImpl<$Res>
    implements _$OrderItemModelCopyWith<$Res> {
  __$OrderItemModelCopyWithImpl(this._self, this._then);

  final _OrderItemModel _self;
  final $Res Function(_OrderItemModel) _then;

/// Create a copy of OrderItemModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? orderId = null,Object? menuId = null,Object? quantity = null,Object? notes = freezed,Object? isKitchenDone = null,Object? menu = freezed,Object? createdAt = freezed,}) {
  return _then(_OrderItemModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String,menuId: null == menuId ? _self.menuId : menuId // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,isKitchenDone: null == isKitchenDone ? _self.isKitchenDone : isKitchenDone // ignore: cast_nullable_to_non_nullable
as bool,menu: freezed == menu ? _self.menu : menu // ignore: cast_nullable_to_non_nullable
as OrderMenuSnippet?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of OrderItemModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderMenuSnippetCopyWith<$Res>? get menu {
    if (_self.menu == null) {
    return null;
  }

  return $OrderMenuSnippetCopyWith<$Res>(_self.menu!, (value) {
    return _then(_self.copyWith(menu: value));
  });
}
}

// dart format on
