// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item_input.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ItemInputCWProxy {
  ItemInput categoryId(String categoryId);

  ItemInput quantity(int quantity);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ItemInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ItemInput(...).copyWith(id: 12, name: "My name")
  /// ```
  ItemInput call({String categoryId, int quantity});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfItemInput.copyWith(...)` or call `instanceOfItemInput.copyWith.fieldName(value)` for a single field.
class _$ItemInputCWProxyImpl implements _$ItemInputCWProxy {
  const _$ItemInputCWProxyImpl(this._value);

  final ItemInput _value;

  @override
  ItemInput categoryId(String categoryId) => call(categoryId: categoryId);

  @override
  ItemInput quantity(int quantity) => call(quantity: quantity);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ItemInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ItemInput(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ItemInput call({
    Object? categoryId = const $CopyWithPlaceholder(),
    Object? quantity = const $CopyWithPlaceholder(),
  }) {
    return ItemInput(
      categoryId:
          categoryId == const $CopyWithPlaceholder() || categoryId == null
          ? _value.categoryId
          // ignore: cast_nullable_to_non_nullable
          : categoryId as String,
      quantity: quantity == const $CopyWithPlaceholder() || quantity == null
          ? _value.quantity
          // ignore: cast_nullable_to_non_nullable
          : quantity as int,
    );
  }
}

extension $ItemInputCopyWith on ItemInput {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfItemInput.copyWith(...)` or `instanceOfItemInput.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ItemInputCWProxy get copyWith => _$ItemInputCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ItemInput _$ItemInputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ItemInput', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['categoryId', 'quantity']);
      final val = ItemInput(
        categoryId: $checkedConvert('categoryId', (v) => v as String),
        quantity: $checkedConvert('quantity', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$ItemInputToJson(ItemInput instance) => <String, dynamic>{
  'categoryId': instance.categoryId,
  'quantity': instance.quantity,
};
