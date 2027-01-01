// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'laundry_load.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LaundryLoadCWProxy {
  LaundryLoad id(String id);

  LaundryLoad name(String name);

  LaundryLoad load(int load);

  LaundryLoad capacity(int capacity);

  LaundryLoad acceptingJobs(bool acceptingJobs);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `LaundryLoad(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// LaundryLoad(...).copyWith(id: 12, name: "My name")
  /// ```
  LaundryLoad call({
    String id,
    String name,
    int load,
    int capacity,
    bool acceptingJobs,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfLaundryLoad.copyWith(...)` or call `instanceOfLaundryLoad.copyWith.fieldName(value)` for a single field.
class _$LaundryLoadCWProxyImpl implements _$LaundryLoadCWProxy {
  const _$LaundryLoadCWProxyImpl(this._value);

  final LaundryLoad _value;

  @override
  LaundryLoad id(String id) => call(id: id);

  @override
  LaundryLoad name(String name) => call(name: name);

  @override
  LaundryLoad load(int load) => call(load: load);

  @override
  LaundryLoad capacity(int capacity) => call(capacity: capacity);

  @override
  LaundryLoad acceptingJobs(bool acceptingJobs) =>
      call(acceptingJobs: acceptingJobs);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `LaundryLoad(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// LaundryLoad(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  LaundryLoad call({
    Object? id = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? load = const $CopyWithPlaceholder(),
    Object? capacity = const $CopyWithPlaceholder(),
    Object? acceptingJobs = const $CopyWithPlaceholder(),
  }) {
    return LaundryLoad(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      name: name == const $CopyWithPlaceholder() || name == null
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      load: load == const $CopyWithPlaceholder() || load == null
          ? _value.load
          // ignore: cast_nullable_to_non_nullable
          : load as int,
      capacity: capacity == const $CopyWithPlaceholder() || capacity == null
          ? _value.capacity
          // ignore: cast_nullable_to_non_nullable
          : capacity as int,
      acceptingJobs:
          acceptingJobs == const $CopyWithPlaceholder() || acceptingJobs == null
          ? _value.acceptingJobs
          // ignore: cast_nullable_to_non_nullable
          : acceptingJobs as bool,
    );
  }
}

extension $LaundryLoadCopyWith on LaundryLoad {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfLaundryLoad.copyWith(...)` or `instanceOfLaundryLoad.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LaundryLoadCWProxy get copyWith => _$LaundryLoadCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LaundryLoad _$LaundryLoadFromJson(Map<String, dynamic> json) =>
    $checkedCreate('LaundryLoad', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['id', 'name', 'load', 'capacity', 'acceptingJobs'],
      );
      final val = LaundryLoad(
        id: $checkedConvert('id', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        load: $checkedConvert('load', (v) => (v as num).toInt()),
        capacity: $checkedConvert('capacity', (v) => (v as num).toInt()),
        acceptingJobs: $checkedConvert('acceptingJobs', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$LaundryLoadToJson(LaundryLoad instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'load': instance.load,
      'capacity': instance.capacity,
      'acceptingJobs': instance.acceptingJobs,
    };
