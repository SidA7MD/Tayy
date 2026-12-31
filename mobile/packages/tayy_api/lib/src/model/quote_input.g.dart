// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quote_input.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$QuoteInputCWProxy {
  QuoteInput items(List<ItemInput> items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `QuoteInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// QuoteInput(...).copyWith(id: 12, name: "My name")
  /// ```
  QuoteInput call({List<ItemInput> items});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfQuoteInput.copyWith(...)` or call `instanceOfQuoteInput.copyWith.fieldName(value)` for a single field.
class _$QuoteInputCWProxyImpl implements _$QuoteInputCWProxy {
  const _$QuoteInputCWProxyImpl(this._value);

  final QuoteInput _value;

  @override
  QuoteInput items(List<ItemInput> items) => call(items: items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `QuoteInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// QuoteInput(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  QuoteInput call({Object? items = const $CopyWithPlaceholder()}) {
    return QuoteInput(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<ItemInput>,
    );
  }
}

extension $QuoteInputCopyWith on QuoteInput {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfQuoteInput.copyWith(...)` or `instanceOfQuoteInput.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$QuoteInputCWProxy get copyWith => _$QuoteInputCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

QuoteInput _$QuoteInputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('QuoteInput', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items']);
      final val = QuoteInput(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => ItemInput.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$QuoteInputToJson(QuoteInput instance) =>
    <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
