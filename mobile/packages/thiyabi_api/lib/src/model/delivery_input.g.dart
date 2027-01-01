// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'delivery_input.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DeliveryInputCWProxy {
  DeliveryInput driverId(String driverId);

  DeliveryInput day(DateTime day);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `DeliveryInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// DeliveryInput(...).copyWith(id: 12, name: "My name")
  /// ```
  DeliveryInput call({String driverId, DateTime day});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfDeliveryInput.copyWith(...)` or call `instanceOfDeliveryInput.copyWith.fieldName(value)` for a single field.
class _$DeliveryInputCWProxyImpl implements _$DeliveryInputCWProxy {
  const _$DeliveryInputCWProxyImpl(this._value);

  final DeliveryInput _value;

  @override
  DeliveryInput driverId(String driverId) => call(driverId: driverId);

  @override
  DeliveryInput day(DateTime day) => call(day: day);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `DeliveryInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// DeliveryInput(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  DeliveryInput call({
    Object? driverId = const $CopyWithPlaceholder(),
    Object? day = const $CopyWithPlaceholder(),
  }) {
    return DeliveryInput(
      driverId: driverId == const $CopyWithPlaceholder() || driverId == null
          ? _value.driverId
          // ignore: cast_nullable_to_non_nullable
          : driverId as String,
      day: day == const $CopyWithPlaceholder() || day == null
          ? _value.day
          // ignore: cast_nullable_to_non_nullable
          : day as DateTime,
    );
  }
}

extension $DeliveryInputCopyWith on DeliveryInput {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfDeliveryInput.copyWith(...)` or `instanceOfDeliveryInput.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DeliveryInputCWProxy get copyWith => _$DeliveryInputCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DeliveryInput _$DeliveryInputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('DeliveryInput', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['driverId', 'day']);
      final val = DeliveryInput(
        driverId: $checkedConvert('driverId', (v) => v as String),
        day: $checkedConvert('day', (v) => DateTime.parse(v as String)),
      );
      return val;
    });

Map<String, dynamic> _$DeliveryInputToJson(DeliveryInput instance) =>
    <String, dynamic>{
      'driverId': instance.driverId,
      'day': instance.day.toIso8601String(),
    };
