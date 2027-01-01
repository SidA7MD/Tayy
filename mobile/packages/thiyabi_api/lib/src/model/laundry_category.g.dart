// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'laundry_category.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LaundryCategoryCWProxy {
  LaundryCategory id(String id);

  LaundryCategory name(Name name);

  LaundryCategory price(int price);

  LaundryCategory quantity(int? quantity);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `LaundryCategory(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// LaundryCategory(...).copyWith(id: 12, name: "My name")
  /// ```
  LaundryCategory call({String id, Name name, int price, int? quantity});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfLaundryCategory.copyWith(...)` or call `instanceOfLaundryCategory.copyWith.fieldName(value)` for a single field.
class _$LaundryCategoryCWProxyImpl implements _$LaundryCategoryCWProxy {
  const _$LaundryCategoryCWProxyImpl(this._value);

  final LaundryCategory _value;

  @override
  LaundryCategory id(String id) => call(id: id);

  @override
  LaundryCategory name(Name name) => call(name: name);

  @override
  LaundryCategory price(int price) => call(price: price);

  @override
  LaundryCategory quantity(int? quantity) => call(quantity: quantity);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `LaundryCategory(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// LaundryCategory(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  LaundryCategory call({
    Object? id = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? price = const $CopyWithPlaceholder(),
    Object? quantity = const $CopyWithPlaceholder(),
  }) {
    return LaundryCategory(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      name: name == const $CopyWithPlaceholder() || name == null
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as Name,
      price: price == const $CopyWithPlaceholder() || price == null
          ? _value.price
          // ignore: cast_nullable_to_non_nullable
          : price as int,
      quantity: quantity == const $CopyWithPlaceholder()
          ? _value.quantity
          // ignore: cast_nullable_to_non_nullable
          : quantity as int?,
    );
  }
}

extension $LaundryCategoryCopyWith on LaundryCategory {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfLaundryCategory.copyWith(...)` or `instanceOfLaundryCategory.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LaundryCategoryCWProxy get copyWith => _$LaundryCategoryCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LaundryCategory _$LaundryCategoryFromJson(Map<String, dynamic> json) =>
    $checkedCreate('LaundryCategory', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['id', 'name', 'price', 'quantity']);
      final val = LaundryCategory(
        id: $checkedConvert('id', (v) => v as String),
        name: $checkedConvert(
          'name',
          (v) => Name.fromJson(v as Map<String, dynamic>),
        ),
        price: $checkedConvert('price', (v) => (v as num).toInt()),
        quantity: $checkedConvert('quantity', (v) => (v as num?)?.toInt()),
      );
      return val;
    });

Map<String, dynamic> _$LaundryCategoryToJson(LaundryCategory instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name.toJson(),
      'price': instance.price,
      'quantity': instance.quantity,
    };
