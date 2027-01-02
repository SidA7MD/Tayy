// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'not_sent.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$NotSentCWProxy {
  NotSent orderCode(String orderCode);

  NotSent reason(NotSentReasonEnum reason);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `NotSent(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// NotSent(...).copyWith(id: 12, name: "My name")
  /// ```
  NotSent call({String orderCode, NotSentReasonEnum reason});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfNotSent.copyWith(...)` or call `instanceOfNotSent.copyWith.fieldName(value)` for a single field.
class _$NotSentCWProxyImpl implements _$NotSentCWProxy {
  const _$NotSentCWProxyImpl(this._value);

  final NotSent _value;

  @override
  NotSent orderCode(String orderCode) => call(orderCode: orderCode);

  @override
  NotSent reason(NotSentReasonEnum reason) => call(reason: reason);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `NotSent(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// NotSent(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  NotSent call({
    Object? orderCode = const $CopyWithPlaceholder(),
    Object? reason = const $CopyWithPlaceholder(),
  }) {
    return NotSent(
      orderCode: orderCode == const $CopyWithPlaceholder() || orderCode == null
          ? _value.orderCode
          // ignore: cast_nullable_to_non_nullable
          : orderCode as String,
      reason: reason == const $CopyWithPlaceholder() || reason == null
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as NotSentReasonEnum,
    );
  }
}

extension $NotSentCopyWith on NotSent {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfNotSent.copyWith(...)` or `instanceOfNotSent.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$NotSentCWProxy get copyWith => _$NotSentCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotSent _$NotSentFromJson(Map<String, dynamic> json) =>
    $checkedCreate('NotSent', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['orderCode', 'reason']);
      final val = NotSent(
        orderCode: $checkedConvert('orderCode', (v) => v as String),
        reason: $checkedConvert(
          'reason',
          (v) => $enumDecode(
            _$NotSentReasonEnumEnumMap,
            v,
            unknownValue: NotSentReasonEnum.unknownDefaultOpenApi,
          ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$NotSentToJson(NotSent instance) => <String, dynamic>{
  'orderCode': instance.orderCode,
  'reason': _$NotSentReasonEnumEnumMap[instance.reason]!,
};

const _$NotSentReasonEnumEnumMap = {
  NotSentReasonEnum.laundryPaused: 'laundry_paused',
  NotSentReasonEnum.laundryOverCapacity: 'laundry_over_capacity',
  NotSentReasonEnum.noDriver: 'no_driver',
  NotSentReasonEnum.onHold: 'on_hold',
  NotSentReasonEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
