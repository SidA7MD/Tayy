// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payout_page.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PayoutPageCWProxy {
  PayoutPage items(List<Payout> items);

  PayoutPage nextCursor(String? nextCursor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PayoutPage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PayoutPage(...).copyWith(id: 12, name: "My name")
  /// ```
  PayoutPage call({List<Payout> items, String? nextCursor});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPayoutPage.copyWith(...)` or call `instanceOfPayoutPage.copyWith.fieldName(value)` for a single field.
class _$PayoutPageCWProxyImpl implements _$PayoutPageCWProxy {
  const _$PayoutPageCWProxyImpl(this._value);

  final PayoutPage _value;

  @override
  PayoutPage items(List<Payout> items) => call(items: items);

  @override
  PayoutPage nextCursor(String? nextCursor) => call(nextCursor: nextCursor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PayoutPage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PayoutPage(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PayoutPage call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
  }) {
    return PayoutPage(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<Payout>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
    );
  }
}

extension $PayoutPageCopyWith on PayoutPage {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPayoutPage.copyWith(...)` or `instanceOfPayoutPage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PayoutPageCWProxy get copyWith => _$PayoutPageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PayoutPage _$PayoutPageFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PayoutPage', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items', 'nextCursor']);
      final val = PayoutPage(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => Payout.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$PayoutPageToJson(PayoutPage instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'nextCursor': instance.nextCursor,
    };
