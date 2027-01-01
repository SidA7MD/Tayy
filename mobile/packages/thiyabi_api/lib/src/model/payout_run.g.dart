// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payout_run.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PayoutRunCWProxy {
  PayoutRun cutoffAt(DateTime cutoffAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PayoutRun(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PayoutRun(...).copyWith(id: 12, name: "My name")
  /// ```
  PayoutRun call({DateTime cutoffAt});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPayoutRun.copyWith(...)` or call `instanceOfPayoutRun.copyWith.fieldName(value)` for a single field.
class _$PayoutRunCWProxyImpl implements _$PayoutRunCWProxy {
  const _$PayoutRunCWProxyImpl(this._value);

  final PayoutRun _value;

  @override
  PayoutRun cutoffAt(DateTime cutoffAt) => call(cutoffAt: cutoffAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PayoutRun(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PayoutRun(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PayoutRun call({Object? cutoffAt = const $CopyWithPlaceholder()}) {
    return PayoutRun(
      cutoffAt: cutoffAt == const $CopyWithPlaceholder() || cutoffAt == null
          ? _value.cutoffAt
          // ignore: cast_nullable_to_non_nullable
          : cutoffAt as DateTime,
    );
  }
}

extension $PayoutRunCopyWith on PayoutRun {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPayoutRun.copyWith(...)` or `instanceOfPayoutRun.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PayoutRunCWProxy get copyWith => _$PayoutRunCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PayoutRun _$PayoutRunFromJson(Map<String, dynamic> json) => $checkedCreate(
  'PayoutRun',
  json,
  ($checkedConvert) {
    $checkKeys(json, requiredKeys: const ['cutoffAt']);
    final val = PayoutRun(
      cutoffAt: $checkedConvert('cutoffAt', (v) => DateTime.parse(v as String)),
    );
    return val;
  },
);

Map<String, dynamic> _$PayoutRunToJson(PayoutRun instance) => <String, dynamic>{
  'cutoffAt': instance.cutoffAt.toIso8601String(),
};
