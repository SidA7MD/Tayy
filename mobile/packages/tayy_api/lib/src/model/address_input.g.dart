// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'address_input.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AddressInputCWProxy {
  AddressInput kind(AddressInputKindEnum kind);

  AddressInput label(String label);

  AddressInput zoneId(String zoneId);

  AddressInput line(String line);

  AddressInput driverNote(String? driverNote);

  AddressInput location(Point location);

  AddressInput isDefault(bool? isDefault);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AddressInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AddressInput(...).copyWith(id: 12, name: "My name")
  /// ```
  AddressInput call({
    AddressInputKindEnum kind,
    String label,
    String zoneId,
    String line,
    String? driverNote,
    Point location,
    bool? isDefault,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAddressInput.copyWith(...)` or call `instanceOfAddressInput.copyWith.fieldName(value)` for a single field.
class _$AddressInputCWProxyImpl implements _$AddressInputCWProxy {
  const _$AddressInputCWProxyImpl(this._value);

  final AddressInput _value;

  @override
  AddressInput kind(AddressInputKindEnum kind) => call(kind: kind);

  @override
  AddressInput label(String label) => call(label: label);

  @override
  AddressInput zoneId(String zoneId) => call(zoneId: zoneId);

  @override
  AddressInput line(String line) => call(line: line);

  @override
  AddressInput driverNote(String? driverNote) => call(driverNote: driverNote);

  @override
  AddressInput location(Point location) => call(location: location);

  @override
  AddressInput isDefault(bool? isDefault) => call(isDefault: isDefault);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AddressInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AddressInput(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AddressInput call({
    Object? kind = const $CopyWithPlaceholder(),
    Object? label = const $CopyWithPlaceholder(),
    Object? zoneId = const $CopyWithPlaceholder(),
    Object? line = const $CopyWithPlaceholder(),
    Object? driverNote = const $CopyWithPlaceholder(),
    Object? location = const $CopyWithPlaceholder(),
    Object? isDefault = const $CopyWithPlaceholder(),
  }) {
    return AddressInput(
      kind: kind == const $CopyWithPlaceholder() || kind == null
          ? _value.kind
          // ignore: cast_nullable_to_non_nullable
          : kind as AddressInputKindEnum,
      label: label == const $CopyWithPlaceholder() || label == null
          ? _value.label
          // ignore: cast_nullable_to_non_nullable
          : label as String,
      zoneId: zoneId == const $CopyWithPlaceholder() || zoneId == null
          ? _value.zoneId
          // ignore: cast_nullable_to_non_nullable
          : zoneId as String,
      line: line == const $CopyWithPlaceholder() || line == null
          ? _value.line
          // ignore: cast_nullable_to_non_nullable
          : line as String,
      driverNote: driverNote == const $CopyWithPlaceholder()
          ? _value.driverNote
          // ignore: cast_nullable_to_non_nullable
          : driverNote as String?,
      location: location == const $CopyWithPlaceholder() || location == null
          ? _value.location
          // ignore: cast_nullable_to_non_nullable
          : location as Point,
      isDefault: isDefault == const $CopyWithPlaceholder()
          ? _value.isDefault
          // ignore: cast_nullable_to_non_nullable
          : isDefault as bool?,
    );
  }
}

extension $AddressInputCopyWith on AddressInput {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAddressInput.copyWith(...)` or `instanceOfAddressInput.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AddressInputCWProxy get copyWith => _$AddressInputCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AddressInput _$AddressInputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AddressInput', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['kind', 'label', 'zoneId', 'line', 'location'],
      );
      final val = AddressInput(
        kind: $checkedConvert(
          'kind',
          (v) => $enumDecode(
            _$AddressInputKindEnumEnumMap,
            v,
            unknownValue: AddressInputKindEnum.unknownDefaultOpenApi,
          ),
        ),
        label: $checkedConvert('label', (v) => v as String),
        zoneId: $checkedConvert('zoneId', (v) => v as String),
        line: $checkedConvert('line', (v) => v as String),
        driverNote: $checkedConvert('driverNote', (v) => v as String?),
        location: $checkedConvert(
          'location',
          (v) => Point.fromJson(v as Map<String, dynamic>),
        ),
        isDefault: $checkedConvert('isDefault', (v) => v as bool?),
      );
      return val;
    });

Map<String, dynamic> _$AddressInputToJson(AddressInput instance) =>
    <String, dynamic>{
      'kind': _$AddressInputKindEnumEnumMap[instance.kind]!,
      'label': instance.label,
      'zoneId': instance.zoneId,
      'line': instance.line,
      'driverNote': ?instance.driverNote,
      'location': instance.location.toJson(),
      'isDefault': ?instance.isDefault,
    };

const _$AddressInputKindEnumEnumMap = {
  AddressInputKindEnum.home: 'home',
  AddressInputKindEnum.work: 'work',
  AddressInputKindEnum.other: 'other',
  AddressInputKindEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
