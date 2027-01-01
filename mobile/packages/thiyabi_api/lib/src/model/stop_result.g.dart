// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stop_result.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$StopResultCWProxy {
  StopResult stop(Stop stop);

  StopResult cashOnHand(int cashOnHand);

  StopResult remaining(int remaining);

  StopResult nextStopId(String? nextStopId);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `StopResult(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// StopResult(...).copyWith(id: 12, name: "My name")
  /// ```
  StopResult call({
    Stop stop,
    int cashOnHand,
    int remaining,
    String? nextStopId,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfStopResult.copyWith(...)` or call `instanceOfStopResult.copyWith.fieldName(value)` for a single field.
class _$StopResultCWProxyImpl implements _$StopResultCWProxy {
  const _$StopResultCWProxyImpl(this._value);

  final StopResult _value;

  @override
  StopResult stop(Stop stop) => call(stop: stop);

  @override
  StopResult cashOnHand(int cashOnHand) => call(cashOnHand: cashOnHand);

  @override
  StopResult remaining(int remaining) => call(remaining: remaining);

  @override
  StopResult nextStopId(String? nextStopId) => call(nextStopId: nextStopId);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `StopResult(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// StopResult(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  StopResult call({
    Object? stop = const $CopyWithPlaceholder(),
    Object? cashOnHand = const $CopyWithPlaceholder(),
    Object? remaining = const $CopyWithPlaceholder(),
    Object? nextStopId = const $CopyWithPlaceholder(),
  }) {
    return StopResult(
      stop: stop == const $CopyWithPlaceholder() || stop == null
          ? _value.stop
          // ignore: cast_nullable_to_non_nullable
          : stop as Stop,
      cashOnHand:
          cashOnHand == const $CopyWithPlaceholder() || cashOnHand == null
          ? _value.cashOnHand
          // ignore: cast_nullable_to_non_nullable
          : cashOnHand as int,
      remaining: remaining == const $CopyWithPlaceholder() || remaining == null
          ? _value.remaining
          // ignore: cast_nullable_to_non_nullable
          : remaining as int,
      nextStopId: nextStopId == const $CopyWithPlaceholder()
          ? _value.nextStopId
          // ignore: cast_nullable_to_non_nullable
          : nextStopId as String?,
    );
  }
}

extension $StopResultCopyWith on StopResult {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfStopResult.copyWith(...)` or `instanceOfStopResult.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$StopResultCWProxy get copyWith => _$StopResultCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StopResult _$StopResultFromJson(Map<String, dynamic> json) =>
    $checkedCreate('StopResult', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['stop', 'cashOnHand', 'remaining', 'nextStopId'],
      );
      final val = StopResult(
        stop: $checkedConvert(
          'stop',
          (v) => Stop.fromJson(v as Map<String, dynamic>),
        ),
        cashOnHand: $checkedConvert('cashOnHand', (v) => (v as num).toInt()),
        remaining: $checkedConvert('remaining', (v) => (v as num).toInt()),
        nextStopId: $checkedConvert('nextStopId', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$StopResultToJson(StopResult instance) =>
    <String, dynamic>{
      'stop': instance.stop.toJson(),
      'cashOnHand': instance.cashOnHand,
      'remaining': instance.remaining,
      'nextStopId': instance.nextStopId,
    };
