// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_category.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminCategoryCWProxy {
  AdminCategory id(String id);

  AdminCategory code(String code);

  AdminCategory name(Name name);

  AdminCategory icon(String icon);

  AdminCategory isActive(bool isActive);

  AdminCategory customerPrice(int customerPrice);

  AdminCategory laundryPrice(int laundryPrice);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminCategory(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminCategory(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminCategory call({
    String id,
    String code,
    Name name,
    String icon,
    bool isActive,
    int customerPrice,
    int laundryPrice,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminCategory.copyWith(...)` or call `instanceOfAdminCategory.copyWith.fieldName(value)` for a single field.
class _$AdminCategoryCWProxyImpl implements _$AdminCategoryCWProxy {
  const _$AdminCategoryCWProxyImpl(this._value);

  final AdminCategory _value;

  @override
  AdminCategory id(String id) => call(id: id);

  @override
  AdminCategory code(String code) => call(code: code);

  @override
  AdminCategory name(Name name) => call(name: name);

  @override
  AdminCategory icon(String icon) => call(icon: icon);

  @override
  AdminCategory isActive(bool isActive) => call(isActive: isActive);

  @override
  AdminCategory customerPrice(int customerPrice) =>
      call(customerPrice: customerPrice);

  @override
  AdminCategory laundryPrice(int laundryPrice) =>
      call(laundryPrice: laundryPrice);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminCategory(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminCategory(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminCategory call({
    Object? id = const $CopyWithPlaceholder(),
    Object? code = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? icon = const $CopyWithPlaceholder(),
    Object? isActive = const $CopyWithPlaceholder(),
    Object? customerPrice = const $CopyWithPlaceholder(),
    Object? laundryPrice = const $CopyWithPlaceholder(),
  }) {
    return AdminCategory(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      code: code == const $CopyWithPlaceholder() || code == null
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
      name: name == const $CopyWithPlaceholder() || name == null
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as Name,
      icon: icon == const $CopyWithPlaceholder() || icon == null
          ? _value.icon
          // ignore: cast_nullable_to_non_nullable
          : icon as String,
      isActive: isActive == const $CopyWithPlaceholder() || isActive == null
          ? _value.isActive
          // ignore: cast_nullable_to_non_nullable
          : isActive as bool,
      customerPrice:
          customerPrice == const $CopyWithPlaceholder() || customerPrice == null
          ? _value.customerPrice
          // ignore: cast_nullable_to_non_nullable
          : customerPrice as int,
      laundryPrice:
          laundryPrice == const $CopyWithPlaceholder() || laundryPrice == null
          ? _value.laundryPrice
          // ignore: cast_nullable_to_non_nullable
          : laundryPrice as int,
    );
  }
}

extension $AdminCategoryCopyWith on AdminCategory {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminCategory.copyWith(...)` or `instanceOfAdminCategory.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminCategoryCWProxy get copyWith => _$AdminCategoryCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminCategory _$AdminCategoryFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminCategory', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'code',
      'name',
      'icon',
      'isActive',
      'customerPrice',
      'laundryPrice',
    ],
  );
  final val = AdminCategory(
    id: $checkedConvert('id', (v) => v as String),
    code: $checkedConvert('code', (v) => v as String),
    name: $checkedConvert(
      'name',
      (v) => Name.fromJson(v as Map<String, dynamic>),
    ),
    icon: $checkedConvert('icon', (v) => v as String),
    isActive: $checkedConvert('isActive', (v) => v as bool),
    customerPrice: $checkedConvert('customerPrice', (v) => (v as num).toInt()),
    laundryPrice: $checkedConvert('laundryPrice', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$AdminCategoryToJson(AdminCategory instance) =>
    <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'name': instance.name.toJson(),
      'icon': instance.icon,
      'isActive': instance.isActive,
      'customerPrice': instance.customerPrice,
      'laundryPrice': instance.laundryPrice,
    };
