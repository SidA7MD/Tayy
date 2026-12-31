// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'handover_input.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$HandoverInputCWProxy {
  HandoverInput declared(int declared);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `HandoverInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// HandoverInput(...).copyWith(id: 12, name: "My name")
  /// ```
  HandoverInput call({int declared});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfHandoverInput.copyWith(...)` or call `instanceOfHandoverInput.copyWith.fieldName(value)` for a single field.
class _$HandoverInputCWProxyImpl implements _$HandoverInputCWProxy {
  const _$HandoverInputCWProxyImpl(this._value);

  final HandoverInput _value;

  @override
  HandoverInput declared(int declared) => call(declared: declared);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `HandoverInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// HandoverInput(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  HandoverInput call({Object? declared = const $CopyWithPlaceholder()}) {
    return HandoverInput(
      declared: declared == const $CopyWithPlaceholder() || declared == null
          ? _value.declared
          // ignore: cast_nullable_to_non_nullable
          : declared as int,
    );
  }
}

extension $HandoverInputCopyWith on HandoverInput {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfHandoverInput.copyWith(...)` or `instanceOfHandoverInput.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$HandoverInputCWProxy get copyWith => _$HandoverInputCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HandoverInput _$HandoverInputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('HandoverInput', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['declared']);
      final val = HandoverInput(
        declared: $checkedConvert('declared', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$HandoverInputToJson(HandoverInput instance) =>
    <String, dynamic>{'declared': instance.declared};
