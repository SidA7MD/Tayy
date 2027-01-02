// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'not_ready.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$NotReadyCWProxy {
  NotReady laundry(String laundry);

  NotReady orderCode(String orderCode);

  NotReady bags(int bags);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `NotReady(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// NotReady(...).copyWith(id: 12, name: "My name")
  /// ```
  NotReady call({String laundry, String orderCode, int bags});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfNotReady.copyWith(...)` or call `instanceOfNotReady.copyWith.fieldName(value)` for a single field.
class _$NotReadyCWProxyImpl implements _$NotReadyCWProxy {
  const _$NotReadyCWProxyImpl(this._value);

  final NotReady _value;

  @override
  NotReady laundry(String laundry) => call(laundry: laundry);

  @override
  NotReady orderCode(String orderCode) => call(orderCode: orderCode);

  @override
  NotReady bags(int bags) => call(bags: bags);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `NotReady(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// NotReady(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  NotReady call({
    Object? laundry = const $CopyWithPlaceholder(),
    Object? orderCode = const $CopyWithPlaceholder(),
    Object? bags = const $CopyWithPlaceholder(),
  }) {
    return NotReady(
      laundry: laundry == const $CopyWithPlaceholder() || laundry == null
          ? _value.laundry
          // ignore: cast_nullable_to_non_nullable
          : laundry as String,
      orderCode: orderCode == const $CopyWithPlaceholder() || orderCode == null
          ? _value.orderCode
          // ignore: cast_nullable_to_non_nullable
          : orderCode as String,
      bags: bags == const $CopyWithPlaceholder() || bags == null
          ? _value.bags
          // ignore: cast_nullable_to_non_nullable
          : bags as int,
    );
  }
}

extension $NotReadyCopyWith on NotReady {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfNotReady.copyWith(...)` or `instanceOfNotReady.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$NotReadyCWProxy get copyWith => _$NotReadyCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotReady _$NotReadyFromJson(Map<String, dynamic> json) =>
    $checkedCreate('NotReady', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['laundry', 'orderCode', 'bags']);
      final val = NotReady(
        laundry: $checkedConvert('laundry', (v) => v as String),
        orderCode: $checkedConvert('orderCode', (v) => v as String),
        bags: $checkedConvert('bags', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$NotReadyToJson(NotReady instance) => <String, dynamic>{
  'laundry': instance.laundry,
  'orderCode': instance.orderCode,
  'bags': instance.bags,
};
