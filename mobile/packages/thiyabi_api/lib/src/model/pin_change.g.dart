// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pin_change.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PinChangeCWProxy {
  PinChange currentPin(String currentPin);

  PinChange newPin(String newPin);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PinChange(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PinChange(...).copyWith(id: 12, name: "My name")
  /// ```
  PinChange call({String currentPin, String newPin});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPinChange.copyWith(...)` or call `instanceOfPinChange.copyWith.fieldName(value)` for a single field.
class _$PinChangeCWProxyImpl implements _$PinChangeCWProxy {
  const _$PinChangeCWProxyImpl(this._value);

  final PinChange _value;

  @override
  PinChange currentPin(String currentPin) => call(currentPin: currentPin);

  @override
  PinChange newPin(String newPin) => call(newPin: newPin);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PinChange(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PinChange(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PinChange call({
    Object? currentPin = const $CopyWithPlaceholder(),
    Object? newPin = const $CopyWithPlaceholder(),
  }) {
    return PinChange(
      currentPin:
          currentPin == const $CopyWithPlaceholder() || currentPin == null
          ? _value.currentPin
          // ignore: cast_nullable_to_non_nullable
          : currentPin as String,
      newPin: newPin == const $CopyWithPlaceholder() || newPin == null
          ? _value.newPin
          // ignore: cast_nullable_to_non_nullable
          : newPin as String,
    );
  }
}

extension $PinChangeCopyWith on PinChange {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPinChange.copyWith(...)` or `instanceOfPinChange.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PinChangeCWProxy get copyWith => _$PinChangeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PinChange _$PinChangeFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PinChange', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['currentPin', 'newPin']);
      final val = PinChange(
        currentPin: $checkedConvert('currentPin', (v) => v as String),
        newPin: $checkedConvert('newPin', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$PinChangeToJson(PinChange instance) => <String, dynamic>{
  'currentPin': instance.currentPin,
  'newPin': instance.newPin,
};
