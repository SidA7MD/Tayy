// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'zone.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ZoneCWProxy {
  Zone id(String id);

  Zone code(String code);

  Zone name(Name name);

  Zone isOpen(bool isOpen);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Zone(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Zone(...).copyWith(id: 12, name: "My name")
  /// ```
  Zone call({String id, String code, Name name, bool isOpen});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfZone.copyWith(...)` or call `instanceOfZone.copyWith.fieldName(value)` for a single field.
class _$ZoneCWProxyImpl implements _$ZoneCWProxy {
  const _$ZoneCWProxyImpl(this._value);

  final Zone _value;

  @override
  Zone id(String id) => call(id: id);

  @override
  Zone code(String code) => call(code: code);

  @override
  Zone name(Name name) => call(name: name);

  @override
  Zone isOpen(bool isOpen) => call(isOpen: isOpen);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Zone(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Zone(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  Zone call({
    Object? id = const $CopyWithPlaceholder(),
    Object? code = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? isOpen = const $CopyWithPlaceholder(),
  }) {
    return Zone(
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
      isOpen: isOpen == const $CopyWithPlaceholder() || isOpen == null
          ? _value.isOpen
          // ignore: cast_nullable_to_non_nullable
          : isOpen as bool,
    );
  }
}

extension $ZoneCopyWith on Zone {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfZone.copyWith(...)` or `instanceOfZone.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ZoneCWProxy get copyWith => _$ZoneCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Zone _$ZoneFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Zone', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['id', 'code', 'name', 'isOpen']);
      final val = Zone(
        id: $checkedConvert('id', (v) => v as String),
        code: $checkedConvert('code', (v) => v as String),
        name: $checkedConvert(
          'name',
          (v) => Name.fromJson(v as Map<String, dynamic>),
        ),
        isOpen: $checkedConvert('isOpen', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$ZoneToJson(Zone instance) => <String, dynamic>{
  'id': instance.id,
  'code': instance.code,
  'name': instance.name.toJson(),
  'isOpen': instance.isOpen,
};
