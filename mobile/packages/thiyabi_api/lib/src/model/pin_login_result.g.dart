// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pin_login_result.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PinLoginResultCWProxy {
  PinLoginResult tokens(Tokens tokens);

  PinLoginResult mustChangePin(bool mustChangePin);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PinLoginResult(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PinLoginResult(...).copyWith(id: 12, name: "My name")
  /// ```
  PinLoginResult call({Tokens tokens, bool mustChangePin});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPinLoginResult.copyWith(...)` or call `instanceOfPinLoginResult.copyWith.fieldName(value)` for a single field.
class _$PinLoginResultCWProxyImpl implements _$PinLoginResultCWProxy {
  const _$PinLoginResultCWProxyImpl(this._value);

  final PinLoginResult _value;

  @override
  PinLoginResult tokens(Tokens tokens) => call(tokens: tokens);

  @override
  PinLoginResult mustChangePin(bool mustChangePin) =>
      call(mustChangePin: mustChangePin);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PinLoginResult(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PinLoginResult(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PinLoginResult call({
    Object? tokens = const $CopyWithPlaceholder(),
    Object? mustChangePin = const $CopyWithPlaceholder(),
  }) {
    return PinLoginResult(
      tokens: tokens == const $CopyWithPlaceholder() || tokens == null
          ? _value.tokens
          // ignore: cast_nullable_to_non_nullable
          : tokens as Tokens,
      mustChangePin:
          mustChangePin == const $CopyWithPlaceholder() || mustChangePin == null
          ? _value.mustChangePin
          // ignore: cast_nullable_to_non_nullable
          : mustChangePin as bool,
    );
  }
}

extension $PinLoginResultCopyWith on PinLoginResult {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPinLoginResult.copyWith(...)` or `instanceOfPinLoginResult.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PinLoginResultCWProxy get copyWith => _$PinLoginResultCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PinLoginResult _$PinLoginResultFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PinLoginResult', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['tokens', 'mustChangePin']);
      final val = PinLoginResult(
        tokens: $checkedConvert(
          'tokens',
          (v) => Tokens.fromJson(v as Map<String, dynamic>),
        ),
        mustChangePin: $checkedConvert('mustChangePin', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$PinLoginResultToJson(PinLoginResult instance) =>
    <String, dynamic>{
      'tokens': instance.tokens.toJson(),
      'mustChangePin': instance.mustChangePin,
    };
