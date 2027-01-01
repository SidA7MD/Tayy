// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'receive_input.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ReceiveInputCWProxy {
  ReceiveInput bagLetters(List<String> bagLetters);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ReceiveInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ReceiveInput(...).copyWith(id: 12, name: "My name")
  /// ```
  ReceiveInput call({List<String> bagLetters});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfReceiveInput.copyWith(...)` or call `instanceOfReceiveInput.copyWith.fieldName(value)` for a single field.
class _$ReceiveInputCWProxyImpl implements _$ReceiveInputCWProxy {
  const _$ReceiveInputCWProxyImpl(this._value);

  final ReceiveInput _value;

  @override
  ReceiveInput bagLetters(List<String> bagLetters) =>
      call(bagLetters: bagLetters);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ReceiveInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ReceiveInput(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ReceiveInput call({Object? bagLetters = const $CopyWithPlaceholder()}) {
    return ReceiveInput(
      bagLetters:
          bagLetters == const $CopyWithPlaceholder() || bagLetters == null
          ? _value.bagLetters
          // ignore: cast_nullable_to_non_nullable
          : bagLetters as List<String>,
    );
  }
}

extension $ReceiveInputCopyWith on ReceiveInput {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfReceiveInput.copyWith(...)` or `instanceOfReceiveInput.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ReceiveInputCWProxy get copyWith => _$ReceiveInputCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReceiveInput _$ReceiveInputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ReceiveInput', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['bagLetters']);
      final val = ReceiveInput(
        bagLetters: $checkedConvert(
          'bagLetters',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ReceiveInputToJson(ReceiveInput instance) =>
    <String, dynamic>{'bagLetters': instance.bagLetters};
