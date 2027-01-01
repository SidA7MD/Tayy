// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_summary_page.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$OrderSummaryPageCWProxy {
  OrderSummaryPage items(List<OrderSummary> items);

  OrderSummaryPage nextCursor(String? nextCursor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `OrderSummaryPage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// OrderSummaryPage(...).copyWith(id: 12, name: "My name")
  /// ```
  OrderSummaryPage call({List<OrderSummary> items, String? nextCursor});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfOrderSummaryPage.copyWith(...)` or call `instanceOfOrderSummaryPage.copyWith.fieldName(value)` for a single field.
class _$OrderSummaryPageCWProxyImpl implements _$OrderSummaryPageCWProxy {
  const _$OrderSummaryPageCWProxyImpl(this._value);

  final OrderSummaryPage _value;

  @override
  OrderSummaryPage items(List<OrderSummary> items) => call(items: items);

  @override
  OrderSummaryPage nextCursor(String? nextCursor) =>
      call(nextCursor: nextCursor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `OrderSummaryPage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// OrderSummaryPage(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  OrderSummaryPage call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
  }) {
    return OrderSummaryPage(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<OrderSummary>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
    );
  }
}

extension $OrderSummaryPageCopyWith on OrderSummaryPage {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfOrderSummaryPage.copyWith(...)` or `instanceOfOrderSummaryPage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$OrderSummaryPageCWProxy get copyWith => _$OrderSummaryPageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderSummaryPage _$OrderSummaryPageFromJson(Map<String, dynamic> json) =>
    $checkedCreate('OrderSummaryPage', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items', 'nextCursor']);
      final val = OrderSummaryPage(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => OrderSummary.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$OrderSummaryPageToJson(OrderSummaryPage instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'nextCursor': instance.nextCursor,
    };
