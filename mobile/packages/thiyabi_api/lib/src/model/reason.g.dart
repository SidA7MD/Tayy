// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reason.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ReasonCWProxy {
  Reason reason(String reason);

  Reason note(String? note);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Reason(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Reason(...).copyWith(id: 12, name: "My name")
  /// ```
  Reason call({String reason, String? note});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfReason.copyWith(...)` or call `instanceOfReason.copyWith.fieldName(value)` for a single field.
class _$ReasonCWProxyImpl implements _$ReasonCWProxy {
  const _$ReasonCWProxyImpl(this._value);

  final Reason _value;

  @override
  Reason reason(String reason) => call(reason: reason);

  @override
  Reason note(String? note) => call(note: note);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Reason(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Reason(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  Reason call({
    Object? reason = const $CopyWithPlaceholder(),
    Object? note = const $CopyWithPlaceholder(),
  }) {
    return Reason(
      reason: reason == const $CopyWithPlaceholder() || reason == null
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as String,
      note: note == const $CopyWithPlaceholder()
          ? _value.note
          // ignore: cast_nullable_to_non_nullable
          : note as String?,
    );
  }
}

extension $ReasonCopyWith on Reason {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfReason.copyWith(...)` or `instanceOfReason.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ReasonCWProxy get copyWith => _$ReasonCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Reason _$ReasonFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Reason', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['reason']);
      final val = Reason(
        reason: $checkedConvert('reason', (v) => v as String),
        note: $checkedConvert('note', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$ReasonToJson(Reason instance) => <String, dynamic>{
  'reason': instance.reason,
  'note': ?instance.note,
};
