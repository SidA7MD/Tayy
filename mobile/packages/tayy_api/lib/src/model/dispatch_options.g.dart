// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dispatch_options.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DispatchOptionsCWProxy {
  DispatchOptions laundries(List<LaundryLoad> laundries);

  DispatchOptions drivers(List<DriverOption> drivers);

  DispatchOptions piecesExpected(int piecesExpected);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `DispatchOptions(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// DispatchOptions(...).copyWith(id: 12, name: "My name")
  /// ```
  DispatchOptions call({
    List<LaundryLoad> laundries,
    List<DriverOption> drivers,
    int piecesExpected,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfDispatchOptions.copyWith(...)` or call `instanceOfDispatchOptions.copyWith.fieldName(value)` for a single field.
class _$DispatchOptionsCWProxyImpl implements _$DispatchOptionsCWProxy {
  const _$DispatchOptionsCWProxyImpl(this._value);

  final DispatchOptions _value;

  @override
  DispatchOptions laundries(List<LaundryLoad> laundries) =>
      call(laundries: laundries);

  @override
  DispatchOptions drivers(List<DriverOption> drivers) => call(drivers: drivers);

  @override
  DispatchOptions piecesExpected(int piecesExpected) =>
      call(piecesExpected: piecesExpected);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `DispatchOptions(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// DispatchOptions(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  DispatchOptions call({
    Object? laundries = const $CopyWithPlaceholder(),
    Object? drivers = const $CopyWithPlaceholder(),
    Object? piecesExpected = const $CopyWithPlaceholder(),
  }) {
    return DispatchOptions(
      laundries: laundries == const $CopyWithPlaceholder() || laundries == null
          ? _value.laundries
          // ignore: cast_nullable_to_non_nullable
          : laundries as List<LaundryLoad>,
      drivers: drivers == const $CopyWithPlaceholder() || drivers == null
          ? _value.drivers
          // ignore: cast_nullable_to_non_nullable
          : drivers as List<DriverOption>,
      piecesExpected:
          piecesExpected == const $CopyWithPlaceholder() ||
              piecesExpected == null
          ? _value.piecesExpected
          // ignore: cast_nullable_to_non_nullable
          : piecesExpected as int,
    );
  }
}

extension $DispatchOptionsCopyWith on DispatchOptions {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfDispatchOptions.copyWith(...)` or `instanceOfDispatchOptions.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DispatchOptionsCWProxy get copyWith => _$DispatchOptionsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DispatchOptions _$DispatchOptionsFromJson(Map<String, dynamic> json) =>
    $checkedCreate('DispatchOptions', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['laundries', 'drivers', 'piecesExpected'],
      );
      final val = DispatchOptions(
        laundries: $checkedConvert(
          'laundries',
          (v) => (v as List<dynamic>)
              .map((e) => LaundryLoad.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        drivers: $checkedConvert(
          'drivers',
          (v) => (v as List<dynamic>)
              .map((e) => DriverOption.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        piecesExpected: $checkedConvert(
          'piecesExpected',
          (v) => (v as num).toInt(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$DispatchOptionsToJson(DispatchOptions instance) =>
    <String, dynamic>{
      'laundries': instance.laundries.map((e) => e.toJson()).toList(),
      'drivers': instance.drivers.map((e) => e.toJson()).toList(),
      'piecesExpected': instance.piecesExpected,
    };
