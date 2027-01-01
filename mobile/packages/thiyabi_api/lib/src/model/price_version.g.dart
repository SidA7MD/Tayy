// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'price_version.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PriceVersionCWProxy {
  PriceVersion id(String id);

  PriceVersion effectiveFrom(DateTime effectiveFrom);

  PriceVersion note(String? note);

  PriceVersion prices(List<PriceRow> prices);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PriceVersion(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PriceVersion(...).copyWith(id: 12, name: "My name")
  /// ```
  PriceVersion call({
    String id,
    DateTime effectiveFrom,
    String? note,
    List<PriceRow> prices,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPriceVersion.copyWith(...)` or call `instanceOfPriceVersion.copyWith.fieldName(value)` for a single field.
class _$PriceVersionCWProxyImpl implements _$PriceVersionCWProxy {
  const _$PriceVersionCWProxyImpl(this._value);

  final PriceVersion _value;

  @override
  PriceVersion id(String id) => call(id: id);

  @override
  PriceVersion effectiveFrom(DateTime effectiveFrom) =>
      call(effectiveFrom: effectiveFrom);

  @override
  PriceVersion note(String? note) => call(note: note);

  @override
  PriceVersion prices(List<PriceRow> prices) => call(prices: prices);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PriceVersion(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PriceVersion(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PriceVersion call({
    Object? id = const $CopyWithPlaceholder(),
    Object? effectiveFrom = const $CopyWithPlaceholder(),
    Object? note = const $CopyWithPlaceholder(),
    Object? prices = const $CopyWithPlaceholder(),
  }) {
    return PriceVersion(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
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

extension $PriceVersionCopyWith on PriceVersion {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPriceVersion.copyWith(...)` or `instanceOfPriceVersion.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PriceVersionCWProxy get copyWith => _$PriceVersionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PriceVersion _$PriceVersionFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PriceVersion', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['id', 'effectiveFrom', 'note', 'prices'],
      );
      final val = PriceVersion(
        id: $checkedConvert('id', (v) => v as String),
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

Map<String, dynamic> _$PriceVersionToJson(PriceVersion instance) =>
    <String, dynamic>{
      'id': instance.id,
      'effectiveFrom': instance.effectiveFrom.toIso8601String(),
      'note': instance.note,
      'prices': instance.prices.map((e) => e.toJson()).toList(),
    };
