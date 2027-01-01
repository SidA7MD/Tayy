// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'price_input.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PriceInputCWProxy {
  PriceInput effectiveFrom(DateTime effectiveFrom);

  PriceInput note(String? note);

  PriceInput prices(List<PriceRow> prices);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PriceInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PriceInput(...).copyWith(id: 12, name: "My name")
  /// ```
  PriceInput call({
    DateTime effectiveFrom,
    String? note,
    List<PriceRow> prices,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPriceInput.copyWith(...)` or call `instanceOfPriceInput.copyWith.fieldName(value)` for a single field.
class _$PriceInputCWProxyImpl implements _$PriceInputCWProxy {
  const _$PriceInputCWProxyImpl(this._value);

  final PriceInput _value;

  @override
  PriceInput effectiveFrom(DateTime effectiveFrom) =>
      call(effectiveFrom: effectiveFrom);

  @override
  PriceInput note(String? note) => call(note: note);

  @override
  PriceInput prices(List<PriceRow> prices) => call(prices: prices);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PriceInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PriceInput(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PriceInput call({
    Object? effectiveFrom = const $CopyWithPlaceholder(),
    Object? note = const $CopyWithPlaceholder(),
    Object? prices = const $CopyWithPlaceholder(),
  }) {
    return PriceInput(
      effectiveFrom:
          effectiveFrom == const $CopyWithPlaceholder() || effectiveFrom == null
          ? _value.effectiveFrom
          // ignore: cast_nullable_to_non_nullable
          : effectiveFrom as DateTime,
      note: note == const $CopyWithPlaceholder()
          ? _value.note
          // ignore: cast_nullable_to_non_nullable
          : note as String?,
      prices: prices == const $CopyWithPlaceholder() || prices == null
          ? _value.prices
          // ignore: cast_nullable_to_non_nullable
          : prices as List<PriceRow>,
    );
  }
}

extension $PriceInputCopyWith on PriceInput {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPriceInput.copyWith(...)` or `instanceOfPriceInput.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PriceInputCWProxy get copyWith => _$PriceInputCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PriceInput _$PriceInputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PriceInput', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['effectiveFrom', 'prices']);
      final val = PriceInput(
        effectiveFrom: $checkedConvert(
          'effectiveFrom',
          (v) => DateTime.parse(v as String),
        ),
        note: $checkedConvert('note', (v) => v as String?),
        prices: $checkedConvert(
          'prices',
          (v) => (v as List<dynamic>)
              .map((e) => PriceRow.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$PriceInputToJson(PriceInput instance) =>
    <String, dynamic>{
      'effectiveFrom': instance.effectiveFrom.toIso8601String(),
      'note': ?instance.note,
      'prices': instance.prices.map((e) => e.toJson()).toList(),
    };
