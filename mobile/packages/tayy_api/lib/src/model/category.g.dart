// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CategoryCWProxy {
  Category id(String id);

  Category code(String code);

  Category name(Name name);

  Category icon(String icon);

  Category price(int price);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Category(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Category(...).copyWith(id: 12, name: "My name")
  /// ```
  Category call({String id, String code, Name name, String icon, int price});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCategory.copyWith(...)` or call `instanceOfCategory.copyWith.fieldName(value)` for a single field.
class _$CategoryCWProxyImpl implements _$CategoryCWProxy {
  const _$CategoryCWProxyImpl(this._value);

  final Category _value;

  @override
  Category id(String id) => call(id: id);

  @override
  Category code(String code) => call(code: code);

  @override
  Category name(Name name) => call(name: name);

  @override
  Category icon(String icon) => call(icon: icon);

  @override
  Category price(int price) => call(price: price);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Category(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Category(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  Category call({
    Object? id = const $CopyWithPlaceholder(),
    Object? code = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? icon = const $CopyWithPlaceholder(),
    Object? price = const $CopyWithPlaceholder(),
  }) {
    return Category(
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
      price: price == const $CopyWithPlaceholder() || price == null
          ? _value.price
          // ignore: cast_nullable_to_non_nullable
          : price as int,
    );
  }
}

extension $CategoryCopyWith on Category {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCategory.copyWith(...)` or `instanceOfCategory.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CategoryCWProxy get copyWith => _$CategoryCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Category _$CategoryFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Category', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['id', 'code', 'name', 'icon', 'price'],
      );
      final val = Category(
        id: $checkedConvert('id', (v) => v as String),
        code: $checkedConvert('code', (v) => v as String),
        name: $checkedConvert(
          'name',
          (v) => Name.fromJson(v as Map<String, dynamic>),
        ),
        icon: $checkedConvert('icon', (v) => v as String),
        price: $checkedConvert('price', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$CategoryToJson(Category instance) => <String, dynamic>{
  'id': instance.id,
  'code': instance.code,
  'name': instance.name.toJson(),
  'icon': instance.icon,
  'price': instance.price,
};
