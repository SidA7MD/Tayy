// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'earnings.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$EarningsCWProxy {
  Earnings total(int total);

  Earnings nextPayoutOn(DateTime nextPayoutOn);

  Earnings days(List<EarningsDay> days);

  Earnings lastPayout(Payout? lastPayout);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Earnings(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Earnings(...).copyWith(id: 12, name: "My name")
  /// ```
  Earnings call({
    int total,
    DateTime nextPayoutOn,
    List<EarningsDay> days,
    Payout? lastPayout,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfEarnings.copyWith(...)` or call `instanceOfEarnings.copyWith.fieldName(value)` for a single field.
class _$EarningsCWProxyImpl implements _$EarningsCWProxy {
  const _$EarningsCWProxyImpl(this._value);

  final Earnings _value;

  @override
  Earnings total(int total) => call(total: total);

  @override
  Earnings nextPayoutOn(DateTime nextPayoutOn) =>
      call(nextPayoutOn: nextPayoutOn);

  @override
  Earnings days(List<EarningsDay> days) => call(days: days);

  @override
  Earnings lastPayout(Payout? lastPayout) => call(lastPayout: lastPayout);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Earnings(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Earnings(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  Earnings call({
    Object? total = const $CopyWithPlaceholder(),
    Object? nextPayoutOn = const $CopyWithPlaceholder(),
    Object? days = const $CopyWithPlaceholder(),
    Object? lastPayout = const $CopyWithPlaceholder(),
  }) {
    return Earnings(
      total: total == const $CopyWithPlaceholder() || total == null
          ? _value.total
          // ignore: cast_nullable_to_non_nullable
          : total as int,
      nextPayoutOn:
          nextPayoutOn == const $CopyWithPlaceholder() || nextPayoutOn == null
          ? _value.nextPayoutOn
          // ignore: cast_nullable_to_non_nullable
          : nextPayoutOn as DateTime,
      days: days == const $CopyWithPlaceholder() || days == null
          ? _value.days
          // ignore: cast_nullable_to_non_nullable
          : days as List<EarningsDay>,
      lastPayout: lastPayout == const $CopyWithPlaceholder()
          ? _value.lastPayout
          // ignore: cast_nullable_to_non_nullable
          : lastPayout as Payout?,
    );
  }
}

extension $EarningsCopyWith on Earnings {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfEarnings.copyWith(...)` or `instanceOfEarnings.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$EarningsCWProxy get copyWith => _$EarningsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Earnings _$EarningsFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Earnings', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['total', 'nextPayoutOn', 'days', 'lastPayout'],
      );
      final val = Earnings(
        total: $checkedConvert('total', (v) => (v as num).toInt()),
        nextPayoutOn: $checkedConvert(
          'nextPayoutOn',
          (v) => DateTime.parse(v as String),
        ),
        days: $checkedConvert(
          'days',
          (v) => (v as List<dynamic>)
              .map((e) => EarningsDay.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        lastPayout: $checkedConvert(
          'lastPayout',
          (v) => v == null ? null : Payout.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$EarningsToJson(Earnings instance) => <String, dynamic>{
  'total': instance.total,
  'nextPayoutOn': instance.nextPayoutOn.toIso8601String(),
  'days': instance.days.map((e) => e.toJson()).toList(),
  'lastPayout': instance.lastPayout?.toJson(),
};
