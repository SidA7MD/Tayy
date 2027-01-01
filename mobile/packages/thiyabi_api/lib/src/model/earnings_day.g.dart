// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'earnings_day.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$EarningsDayCWProxy {
  EarningsDay day(DateTime day);

  EarningsDay orders(int orders);

  EarningsDay pieces(int pieces);

  EarningsDay amount(int amount);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `EarningsDay(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// EarningsDay(...).copyWith(id: 12, name: "My name")
  /// ```
  EarningsDay call({DateTime day, int orders, int pieces, int amount});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfEarningsDay.copyWith(...)` or call `instanceOfEarningsDay.copyWith.fieldName(value)` for a single field.
class _$EarningsDayCWProxyImpl implements _$EarningsDayCWProxy {
  const _$EarningsDayCWProxyImpl(this._value);

  final EarningsDay _value;

  @override
  EarningsDay day(DateTime day) => call(day: day);

  @override
  EarningsDay orders(int orders) => call(orders: orders);

  @override
  EarningsDay pieces(int pieces) => call(pieces: pieces);

  @override
  EarningsDay amount(int amount) => call(amount: amount);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `EarningsDay(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// EarningsDay(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  EarningsDay call({
    Object? day = const $CopyWithPlaceholder(),
    Object? orders = const $CopyWithPlaceholder(),
    Object? pieces = const $CopyWithPlaceholder(),
    Object? amount = const $CopyWithPlaceholder(),
  }) {
    return EarningsDay(
      day: day == const $CopyWithPlaceholder() || day == null
          ? _value.day
          // ignore: cast_nullable_to_non_nullable
          : day as DateTime,
      orders: orders == const $CopyWithPlaceholder() || orders == null
          ? _value.orders
          // ignore: cast_nullable_to_non_nullable
          : orders as int,
      pieces: pieces == const $CopyWithPlaceholder() || pieces == null
          ? _value.pieces
          // ignore: cast_nullable_to_non_nullable
          : pieces as int,
      amount: amount == const $CopyWithPlaceholder() || amount == null
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as int,
    );
  }
}

extension $EarningsDayCopyWith on EarningsDay {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfEarningsDay.copyWith(...)` or `instanceOfEarningsDay.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$EarningsDayCWProxy get copyWith => _$EarningsDayCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EarningsDay _$EarningsDayFromJson(Map<String, dynamic> json) => $checkedCreate(
  'EarningsDay',
  json,
  ($checkedConvert) {
    $checkKeys(json, requiredKeys: const ['day', 'orders', 'pieces', 'amount']);
    final val = EarningsDay(
      day: $checkedConvert('day', (v) => DateTime.parse(v as String)),
      orders: $checkedConvert('orders', (v) => (v as num).toInt()),
      pieces: $checkedConvert('pieces', (v) => (v as num).toInt()),
      amount: $checkedConvert('amount', (v) => (v as num).toInt()),
    );
    return val;
  },
);

Map<String, dynamic> _$EarningsDayToJson(EarningsDay instance) =>
    <String, dynamic>{
      'day': instance.day.toIso8601String(),
      'orders': instance.orders,
      'pieces': instance.pieces,
      'amount': instance.amount,
    };
