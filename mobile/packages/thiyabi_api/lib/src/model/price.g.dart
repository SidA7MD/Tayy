// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'price.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PriceCWProxy {
  Price kind(PriceKindEnum kind);

  Price lines(List<PriceLine> lines);

  Price pieces(int pieces);

  Price itemsTotal(int itemsTotal);

  Price deliveryFee(int deliveryFee);

  Price discount(int discount);

  Price adjustment(int adjustment);

  Price total(int total);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Price(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Price(...).copyWith(id: 12, name: "My name")
  /// ```
  Price call({
    PriceKindEnum kind,
    List<PriceLine> lines,
    int pieces,
    int itemsTotal,
    int deliveryFee,
    int discount,
    int adjustment,
    int total,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPrice.copyWith(...)` or call `instanceOfPrice.copyWith.fieldName(value)` for a single field.
class _$PriceCWProxyImpl implements _$PriceCWProxy {
  const _$PriceCWProxyImpl(this._value);

  final Price _value;

  @override
  Price kind(PriceKindEnum kind) => call(kind: kind);

  @override
  Price lines(List<PriceLine> lines) => call(lines: lines);

  @override
  Price pieces(int pieces) => call(pieces: pieces);

  @override
  Price itemsTotal(int itemsTotal) => call(itemsTotal: itemsTotal);

  @override
  Price deliveryFee(int deliveryFee) => call(deliveryFee: deliveryFee);

  @override
  Price discount(int discount) => call(discount: discount);

  @override
  Price adjustment(int adjustment) => call(adjustment: adjustment);

  @override
  Price total(int total) => call(total: total);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Price(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Price(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  Price call({
    Object? kind = const $CopyWithPlaceholder(),
    Object? lines = const $CopyWithPlaceholder(),
    Object? pieces = const $CopyWithPlaceholder(),
    Object? itemsTotal = const $CopyWithPlaceholder(),
    Object? deliveryFee = const $CopyWithPlaceholder(),
    Object? discount = const $CopyWithPlaceholder(),
    Object? adjustment = const $CopyWithPlaceholder(),
    Object? total = const $CopyWithPlaceholder(),
  }) {
    return Price(
      kind: kind == const $CopyWithPlaceholder() || kind == null
          ? _value.kind
          // ignore: cast_nullable_to_non_nullable
          : kind as PriceKindEnum,
      lines: lines == const $CopyWithPlaceholder() || lines == null
          ? _value.lines
          // ignore: cast_nullable_to_non_nullable
          : lines as List<PriceLine>,
      pieces: pieces == const $CopyWithPlaceholder() || pieces == null
          ? _value.pieces
          // ignore: cast_nullable_to_non_nullable
          : pieces as int,
      itemsTotal:
          itemsTotal == const $CopyWithPlaceholder() || itemsTotal == null
          ? _value.itemsTotal
          // ignore: cast_nullable_to_non_nullable
          : itemsTotal as int,
      deliveryFee:
          deliveryFee == const $CopyWithPlaceholder() || deliveryFee == null
          ? _value.deliveryFee
          // ignore: cast_nullable_to_non_nullable
          : deliveryFee as int,
      discount: discount == const $CopyWithPlaceholder() || discount == null
          ? _value.discount
          // ignore: cast_nullable_to_non_nullable
          : discount as int,
      adjustment:
          adjustment == const $CopyWithPlaceholder() || adjustment == null
          ? _value.adjustment
          // ignore: cast_nullable_to_non_nullable
          : adjustment as int,
      total: total == const $CopyWithPlaceholder() || total == null
          ? _value.total
          // ignore: cast_nullable_to_non_nullable
          : total as int,
    );
  }
}

extension $PriceCopyWith on Price {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPrice.copyWith(...)` or `instanceOfPrice.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PriceCWProxy get copyWith => _$PriceCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Price _$PriceFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Price', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'kind',
          'lines',
          'pieces',
          'itemsTotal',
          'deliveryFee',
          'discount',
          'adjustment',
          'total',
        ],
      );
      final val = Price(
        kind: $checkedConvert(
          'kind',
          (v) => $enumDecode(
            _$PriceKindEnumEnumMap,
            v,
            unknownValue: PriceKindEnum.unknownDefaultOpenApi,
          ),
        ),
        lines: $checkedConvert(
          'lines',
          (v) => (v as List<dynamic>)
              .map((e) => PriceLine.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        pieces: $checkedConvert('pieces', (v) => (v as num).toInt()),
        itemsTotal: $checkedConvert('itemsTotal', (v) => (v as num).toInt()),
        deliveryFee: $checkedConvert('deliveryFee', (v) => (v as num).toInt()),
        discount: $checkedConvert('discount', (v) => (v as num).toInt()),
        adjustment: $checkedConvert('adjustment', (v) => (v as num).toInt()),
        total: $checkedConvert('total', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$PriceToJson(Price instance) => <String, dynamic>{
  'kind': _$PriceKindEnumEnumMap[instance.kind]!,
  'lines': instance.lines.map((e) => e.toJson()).toList(),
  'pieces': instance.pieces,
  'itemsTotal': instance.itemsTotal,
  'deliveryFee': instance.deliveryFee,
  'discount': instance.discount,
  'adjustment': instance.adjustment,
  'total': instance.total,
};

const _$PriceKindEnumEnumMap = {
  PriceKindEnum.estimate: 'estimate',
  PriceKindEnum.final_: 'final',
  PriceKindEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
