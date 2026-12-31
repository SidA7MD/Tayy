// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'price_row.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PriceRowCWProxy {
  PriceRow categoryId(String categoryId);

  PriceRow customerPrice(int customerPrice);

  PriceRow laundryPrice(int laundryPrice);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PriceRow(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PriceRow(...).copyWith(id: 12, name: "My name")
  /// ```
  PriceRow call({String categoryId, int customerPrice, int laundryPrice});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPriceRow.copyWith(...)` or call `instanceOfPriceRow.copyWith.fieldName(value)` for a single field.
class _$PriceRowCWProxyImpl implements _$PriceRowCWProxy {
  const _$PriceRowCWProxyImpl(this._value);

  final PriceRow _value;

  @override
  PriceRow categoryId(String categoryId) => call(categoryId: categoryId);

  @override
  PriceRow customerPrice(int customerPrice) =>
      call(customerPrice: customerPrice);

  @override
  PriceRow laundryPrice(int laundryPrice) => call(laundryPrice: laundryPrice);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PriceRow(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PriceRow(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PriceRow call({
    Object? categoryId = const $CopyWithPlaceholder(),
    Object? customerPrice = const $CopyWithPlaceholder(),
    Object? laundryPrice = const $CopyWithPlaceholder(),
  }) {
    return PriceRow(
      categoryId:
          categoryId == const $CopyWithPlaceholder() || categoryId == null
          ? _value.categoryId
          // ignore: cast_nullable_to_non_nullable
          : categoryId as String,
      customerPrice:
          customerPrice == const $CopyWithPlaceholder() || customerPrice == null
          ? _value.customerPrice
          // ignore: cast_nullable_to_non_nullable
          : customerPrice as int,
      laundryPrice:
          laundryPrice == const $CopyWithPlaceholder() || laundryPrice == null
          ? _value.laundryPrice
          // ignore: cast_nullable_to_non_nullable
          : laundryPrice as int,
    );
  }
}

extension $PriceRowCopyWith on PriceRow {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPriceRow.copyWith(...)` or `instanceOfPriceRow.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PriceRowCWProxy get copyWith => _$PriceRowCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PriceRow _$PriceRowFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PriceRow', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['categoryId', 'customerPrice', 'laundryPrice'],
  );
  final val = PriceRow(
    categoryId: $checkedConvert('categoryId', (v) => v as String),
    customerPrice: $checkedConvert('customerPrice', (v) => (v as num).toInt()),
    laundryPrice: $checkedConvert('laundryPrice', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$PriceRowToJson(PriceRow instance) => <String, dynamic>{
  'categoryId': instance.categoryId,
  'customerPrice': instance.customerPrice,
  'laundryPrice': instance.laundryPrice,
};
