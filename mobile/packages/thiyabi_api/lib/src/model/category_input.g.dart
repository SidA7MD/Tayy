// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category_input.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CategoryInputCWProxy {
  CategoryInput code(String code);

  CategoryInput name(Name name);

  CategoryInput icon(String icon);

  CategoryInput isActive(bool? isActive);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CategoryInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CategoryInput(...).copyWith(id: 12, name: "My name")
  /// ```
  CategoryInput call({String code, Name name, String icon, bool? isActive});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCategoryInput.copyWith(...)` or call `instanceOfCategoryInput.copyWith.fieldName(value)` for a single field.
class _$CategoryInputCWProxyImpl implements _$CategoryInputCWProxy {
  const _$CategoryInputCWProxyImpl(this._value);

  final CategoryInput _value;

  @override
  CategoryInput code(String code) => call(code: code);

  @override
  CategoryInput name(Name name) => call(name: name);

  @override
  CategoryInput icon(String icon) => call(icon: icon);

  @override
  CategoryInput isActive(bool? isActive) => call(isActive: isActive);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CategoryInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CategoryInput(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CategoryInput call({
    Object? code = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? icon = const $CopyWithPlaceholder(),
    Object? isActive = const $CopyWithPlaceholder(),
  }) {
    return CategoryInput(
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
      isActive: isActive == const $CopyWithPlaceholder()
          ? _value.isActive
          // ignore: cast_nullable_to_non_nullable
          : isActive as bool?,
    );
  }
}

extension $CategoryInputCopyWith on CategoryInput {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCategoryInput.copyWith(...)` or `instanceOfCategoryInput.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CategoryInputCWProxy get copyWith => _$CategoryInputCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CategoryInput _$CategoryInputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CategoryInput', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['code', 'name', 'icon']);
      final val = CategoryInput(
        code: $checkedConvert('code', (v) => v as String),
        name: $checkedConvert(
          'name',
          (v) => Name.fromJson(v as Map<String, dynamic>),
        ),
        icon: $checkedConvert('icon', (v) => v as String),
        isActive: $checkedConvert('isActive', (v) => v as bool?),
      );
      return val;
    });

Map<String, dynamic> _$CategoryInputToJson(CategoryInput instance) =>
    <String, dynamic>{
      'code': instance.code,
      'name': instance.name.toJson(),
      'icon': instance.icon,
      'isActive': ?instance.isActive,
    };
