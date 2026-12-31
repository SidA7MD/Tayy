// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'zone_input.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ZoneInputCWProxy {
  ZoneInput code(String code);

  ZoneInput name(Name name);

  ZoneInput isOpen(bool isOpen);

  ZoneInput area(Map<String, Object>? area);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ZoneInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ZoneInput(...).copyWith(id: 12, name: "My name")
  /// ```
  ZoneInput call({
    String code,
    Name name,
    bool isOpen,
    Map<String, Object>? area,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfZoneInput.copyWith(...)` or call `instanceOfZoneInput.copyWith.fieldName(value)` for a single field.
class _$ZoneInputCWProxyImpl implements _$ZoneInputCWProxy {
  const _$ZoneInputCWProxyImpl(this._value);

  final ZoneInput _value;

  @override
  ZoneInput code(String code) => call(code: code);

  @override
  ZoneInput name(Name name) => call(name: name);

  @override
  ZoneInput isOpen(bool isOpen) => call(isOpen: isOpen);

  @override
  ZoneInput area(Map<String, Object>? area) => call(area: area);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ZoneInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ZoneInput(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ZoneInput call({
    Object? code = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? isOpen = const $CopyWithPlaceholder(),
    Object? area = const $CopyWithPlaceholder(),
  }) {
    return ZoneInput(
      code: code == const $CopyWithPlaceholder() || code == null
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
      name: name == const $CopyWithPlaceholder() || name == null
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as Name,
      isOpen: isOpen == const $CopyWithPlaceholder() || isOpen == null
          ? _value.isOpen
          // ignore: cast_nullable_to_non_nullable
          : isOpen as bool,
      area: area == const $CopyWithPlaceholder()
          ? _value.area
          // ignore: cast_nullable_to_non_nullable
          : area as Map<String, Object>?,
    );
  }
}

extension $ZoneInputCopyWith on ZoneInput {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfZoneInput.copyWith(...)` or `instanceOfZoneInput.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ZoneInputCWProxy get copyWith => _$ZoneInputCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ZoneInput _$ZoneInputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ZoneInput', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['code', 'name', 'isOpen']);
      final val = ZoneInput(
        code: $checkedConvert('code', (v) => v as String),
        name: $checkedConvert(
          'name',
          (v) => Name.fromJson(v as Map<String, dynamic>),
        ),
        isOpen: $checkedConvert('isOpen', (v) => v as bool),
        area: $checkedConvert(
          'area',
          (v) => (v as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, e as Object),
          ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ZoneInputToJson(ZoneInput instance) => <String, dynamic>{
  'code': instance.code,
  'name': instance.name.toJson(),
  'isOpen': instance.isOpen,
  'area': ?instance.area,
};
