// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'price_line.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PriceLineCWProxy {
  PriceLine category(Name category);

  PriceLine quantity(int quantity);

  PriceLine unitPrice(int unitPrice);

  PriceLine amount(int amount);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PriceLine(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PriceLine(...).copyWith(id: 12, name: "My name")
  /// ```
  PriceLine call({Name category, int quantity, int unitPrice, int amount});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPriceLine.copyWith(...)` or call `instanceOfPriceLine.copyWith.fieldName(value)` for a single field.
class _$PriceLineCWProxyImpl implements _$PriceLineCWProxy {
  const _$PriceLineCWProxyImpl(this._value);

  final PriceLine _value;

  @override
  PriceLine category(Name category) => call(category: category);

  @override
  PriceLine quantity(int quantity) => call(quantity: quantity);

  @override
  PriceLine unitPrice(int unitPrice) => call(unitPrice: unitPrice);

  @override
  PriceLine amount(int amount) => call(amount: amount);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PriceLine(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PriceLine(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PriceLine call({
    Object? category = const $CopyWithPlaceholder(),
    Object? quantity = const $CopyWithPlaceholder(),
    Object? unitPrice = const $CopyWithPlaceholder(),
    Object? amount = const $CopyWithPlaceholder(),
  }) {
    return PriceLine(
      category: category == const $CopyWithPlaceholder() || category == null
          ? _value.category
          // ignore: cast_nullable_to_non_nullable
          : category as Name,
      quantity: quantity == const $CopyWithPlaceholder() || quantity == null
          ? _value.quantity
          // ignore: cast_nullable_to_non_nullable
          : quantity as int,
      unitPrice: unitPrice == const $CopyWithPlaceholder() || unitPrice == null
          ? _value.unitPrice
          // ignore: cast_nullable_to_non_nullable
          : unitPrice as int,
      amount: amount == const $CopyWithPlaceholder() || amount == null
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as int,
    );
  }
}

extension $PriceLineCopyWith on PriceLine {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPriceLine.copyWith(...)` or `instanceOfPriceLine.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PriceLineCWProxy get copyWith => _$PriceLineCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PriceLine _$PriceLineFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PriceLine', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['category', 'quantity', 'unitPrice', 'amount'],
      );
      final val = PriceLine(
        category: $checkedConvert(
          'category',
          (v) => Name.fromJson(v as Map<String, dynamic>),
        ),
        quantity: $checkedConvert('quantity', (v) => (v as num).toInt()),
        unitPrice: $checkedConvert('unitPrice', (v) => (v as num).toInt()),
        amount: $checkedConvert('amount', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$PriceLineToJson(PriceLine instance) => <String, dynamic>{
  'category': instance.category.toJson(),
  'quantity': instance.quantity,
  'unitPrice': instance.unitPrice,
  'amount': instance.amount,
};
