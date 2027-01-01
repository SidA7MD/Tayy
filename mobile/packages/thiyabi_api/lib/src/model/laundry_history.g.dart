// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'laundry_history.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LaundryHistoryCWProxy {
  LaundryHistory month(String? month);

  LaundryHistory orders(int orders);

  LaundryHistory pieces(int pieces);

  LaundryHistory amount(int amount);

  LaundryHistory items(List<LaundryHistoryItem> items);

  LaundryHistory nextCursor(String? nextCursor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `LaundryHistory(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// LaundryHistory(...).copyWith(id: 12, name: "My name")
  /// ```
  LaundryHistory call({
    String? month,
    int orders,
    int pieces,
    int amount,
    List<LaundryHistoryItem> items,
    String? nextCursor,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfLaundryHistory.copyWith(...)` or call `instanceOfLaundryHistory.copyWith.fieldName(value)` for a single field.
class _$LaundryHistoryCWProxyImpl implements _$LaundryHistoryCWProxy {
  const _$LaundryHistoryCWProxyImpl(this._value);

  final LaundryHistory _value;

  @override
  LaundryHistory month(String? month) => call(month: month);

  @override
  LaundryHistory orders(int orders) => call(orders: orders);

  @override
  LaundryHistory pieces(int pieces) => call(pieces: pieces);

  @override
  LaundryHistory amount(int amount) => call(amount: amount);

  @override
  LaundryHistory items(List<LaundryHistoryItem> items) => call(items: items);

  @override
  LaundryHistory nextCursor(String? nextCursor) => call(nextCursor: nextCursor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `LaundryHistory(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// LaundryHistory(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  LaundryHistory call({
    Object? month = const $CopyWithPlaceholder(),
    Object? orders = const $CopyWithPlaceholder(),
    Object? pieces = const $CopyWithPlaceholder(),
    Object? amount = const $CopyWithPlaceholder(),
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
  }) {
    return LaundryHistory(
      month: month == const $CopyWithPlaceholder()
          ? _value.month
          // ignore: cast_nullable_to_non_nullable
          : month as String?,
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
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<LaundryHistoryItem>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
    );
  }
}

extension $LaundryHistoryCopyWith on LaundryHistory {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfLaundryHistory.copyWith(...)` or `instanceOfLaundryHistory.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LaundryHistoryCWProxy get copyWith => _$LaundryHistoryCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LaundryHistory _$LaundryHistoryFromJson(Map<String, dynamic> json) =>
    $checkedCreate('LaundryHistory', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'month',
          'orders',
          'pieces',
          'amount',
          'items',
          'nextCursor',
        ],
      );
      final val = LaundryHistory(
        month: $checkedConvert('month', (v) => v as String?),
        orders: $checkedConvert('orders', (v) => (v as num).toInt()),
        pieces: $checkedConvert('pieces', (v) => (v as num).toInt()),
        amount: $checkedConvert('amount', (v) => (v as num).toInt()),
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map(
                (e) => LaundryHistoryItem.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
        nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$LaundryHistoryToJson(LaundryHistory instance) =>
    <String, dynamic>{
      'month': instance.month,
      'orders': instance.orders,
      'pieces': instance.pieces,
      'amount': instance.amount,
      'items': instance.items.map((e) => e.toJson()).toList(),
      'nextCursor': instance.nextCursor,
    };
