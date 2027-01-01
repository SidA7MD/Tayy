// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'count_input.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CountInputCWProxy {
  CountInput items(List<ItemInput> items);

  CountInput note(String? note);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CountInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CountInput(...).copyWith(id: 12, name: "My name")
  /// ```
  CountInput call({List<ItemInput> items, String? note});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCountInput.copyWith(...)` or call `instanceOfCountInput.copyWith.fieldName(value)` for a single field.
class _$CountInputCWProxyImpl implements _$CountInputCWProxy {
  const _$CountInputCWProxyImpl(this._value);

  final CountInput _value;

  @override
  CountInput items(List<ItemInput> items) => call(items: items);

  @override
  CountInput note(String? note) => call(note: note);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CountInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CountInput(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CountInput call({
    Object? items = const $CopyWithPlaceholder(),
    Object? note = const $CopyWithPlaceholder(),
  }) {
    return CountInput(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<ItemInput>,
      note: note == const $CopyWithPlaceholder()
          ? _value.note
          // ignore: cast_nullable_to_non_nullable
          : note as String?,
    );
  }
}

extension $CountInputCopyWith on CountInput {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCountInput.copyWith(...)` or `instanceOfCountInput.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CountInputCWProxy get copyWith => _$CountInputCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CountInput _$CountInputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CountInput', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items']);
      final val = CountInput(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => ItemInput.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        note: $checkedConvert('note', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$CountInputToJson(CountInput instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'note': ?instance.note,
    };
