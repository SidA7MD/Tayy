// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'address.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AddressCWProxy {
  Address id(String id);

  Address kind(AddressKindEnum kind);

  Address label(String label);

  Address zone(Zone zone);

  Address line(String line);

  Address driverNote(String? driverNote);

  Address location(Point location);

  Address isDefault(bool isDefault);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Address(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Address(...).copyWith(id: 12, name: "My name")
  /// ```
  Address call({
    String id,
    AddressKindEnum kind,
    String label,
    Zone zone,
    String line,
    String? driverNote,
    Point location,
    bool isDefault,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAddress.copyWith(...)` or call `instanceOfAddress.copyWith.fieldName(value)` for a single field.
class _$AddressCWProxyImpl implements _$AddressCWProxy {
  const _$AddressCWProxyImpl(this._value);

  final Address _value;

  @override
  Address id(String id) => call(id: id);

  @override
  Address kind(AddressKindEnum kind) => call(kind: kind);

  @override
  Address label(String label) => call(label: label);

  @override
  Address zone(Zone zone) => call(zone: zone);

  @override
  Address line(String line) => call(line: line);

  @override
  Address driverNote(String? driverNote) => call(driverNote: driverNote);

  @override
  Address location(Point location) => call(location: location);

  @override
  Address isDefault(bool isDefault) => call(isDefault: isDefault);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Address(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Address(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  Address call({
    Object? id = const $CopyWithPlaceholder(),
    Object? kind = const $CopyWithPlaceholder(),
    Object? label = const $CopyWithPlaceholder(),
    Object? zone = const $CopyWithPlaceholder(),
    Object? line = const $CopyWithPlaceholder(),
    Object? driverNote = const $CopyWithPlaceholder(),
    Object? location = const $CopyWithPlaceholder(),
    Object? isDefault = const $CopyWithPlaceholder(),
  }) {
    return Address(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      kind: kind == const $CopyWithPlaceholder() || kind == null
          ? _value.kind
          // ignore: cast_nullable_to_non_nullable
          : kind as AddressKindEnum,
      label: label == const $CopyWithPlaceholder() || label == null
          ? _value.label
          // ignore: cast_nullable_to_non_nullable
          : label as String,
      zone: zone == const $CopyWithPlaceholder() || zone == null
          ? _value.zone
          // ignore: cast_nullable_to_non_nullable
          : zone as Zone,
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
      isDefault: isDefault == const $CopyWithPlaceholder() || isDefault == null
          ? _value.isDefault
          // ignore: cast_nullable_to_non_nullable
          : isDefault as bool,
    );
  }
}

extension $AddressCopyWith on Address {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAddress.copyWith(...)` or `instanceOfAddress.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AddressCWProxy get copyWith => _$AddressCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Address _$AddressFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Address', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'kind',
          'label',
          'zone',
          'line',
          'driverNote',
          'location',
          'isDefault',
        ],
      );
      final val = Address(
        id: $checkedConvert('id', (v) => v as String),
        kind: $checkedConvert(
          'kind',
          (v) => $enumDecode(
            _$AddressKindEnumEnumMap,
            v,
            unknownValue: AddressKindEnum.unknownDefaultOpenApi,
          ),
        ),
        label: $checkedConvert('label', (v) => v as String),
        zone: $checkedConvert(
          'zone',
          (v) => Zone.fromJson(v as Map<String, dynamic>),
        ),
        line: $checkedConvert('line', (v) => v as String),
        driverNote: $checkedConvert('driverNote', (v) => v as String?),
        location: $checkedConvert(
          'location',
          (v) => Point.fromJson(v as Map<String, dynamic>),
        ),
        isDefault: $checkedConvert('isDefault', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$AddressToJson(Address instance) => <String, dynamic>{
  'id': instance.id,
  'kind': _$AddressKindEnumEnumMap[instance.kind]!,
  'label': instance.label,
  'zone': instance.zone.toJson(),
  'line': instance.line,
  'driverNote': instance.driverNote,
  'location': instance.location.toJson(),
  'isDefault': instance.isDefault,
};

const _$AddressKindEnumEnumMap = {
  AddressKindEnum.home: 'home',
  AddressKindEnum.work: 'work',
  AddressKindEnum.other: 'other',
  AddressKindEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
