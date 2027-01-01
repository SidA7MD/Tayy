// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'new_pin.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$NewPinCWProxy {
  NewPin userId(String userId);

  NewPin temporaryPin(String temporaryPin);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `NewPin(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// NewPin(...).copyWith(id: 12, name: "My name")
  /// ```
  NewPin call({String userId, String temporaryPin});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfNewPin.copyWith(...)` or call `instanceOfNewPin.copyWith.fieldName(value)` for a single field.
class _$NewPinCWProxyImpl implements _$NewPinCWProxy {
  const _$NewPinCWProxyImpl(this._value);

  final NewPin _value;

  @override
  NewPin userId(String userId) => call(userId: userId);

  @override
  NewPin temporaryPin(String temporaryPin) => call(temporaryPin: temporaryPin);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `NewPin(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// NewPin(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  NewPin call({
    Object? userId = const $CopyWithPlaceholder(),
    Object? temporaryPin = const $CopyWithPlaceholder(),
  }) {
    return NewPin(
      userId: userId == const $CopyWithPlaceholder() || userId == null
          ? _value.userId
          // ignore: cast_nullable_to_non_nullable
          : userId as String,
      temporaryPin:
          temporaryPin == const $CopyWithPlaceholder() || temporaryPin == null
          ? _value.temporaryPin
          // ignore: cast_nullable_to_non_nullable
          : temporaryPin as String,
    );
  }
}

extension $NewPinCopyWith on NewPin {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfNewPin.copyWith(...)` or `instanceOfNewPin.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$NewPinCWProxy get copyWith => _$NewPinCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NewPin _$NewPinFromJson(Map<String, dynamic> json) =>
    $checkedCreate('NewPin', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['userId', 'temporaryPin']);
      final val = NewPin(
        userId: $checkedConvert('userId', (v) => v as String),
        temporaryPin: $checkedConvert('temporaryPin', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$NewPinToJson(NewPin instance) => <String, dynamic>{
  'userId': instance.userId,
  'temporaryPin': instance.temporaryPin,
};
