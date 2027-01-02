// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'release_input.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ReleaseInputCWProxy {
  ReleaseInput note(String? note);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ReleaseInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ReleaseInput(...).copyWith(id: 12, name: "My name")
  /// ```
  ReleaseInput call({String? note});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfReleaseInput.copyWith(...)` or call `instanceOfReleaseInput.copyWith.fieldName(value)` for a single field.
class _$ReleaseInputCWProxyImpl implements _$ReleaseInputCWProxy {
  const _$ReleaseInputCWProxyImpl(this._value);

  final ReleaseInput _value;

  @override
  ReleaseInput note(String? note) => call(note: note);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ReleaseInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ReleaseInput(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ReleaseInput call({Object? note = const $CopyWithPlaceholder()}) {
    return ReleaseInput(
      note: note == const $CopyWithPlaceholder()
          ? _value.note
          // ignore: cast_nullable_to_non_nullable
          : note as String?,
    );
  }
}

extension $ReleaseInputCopyWith on ReleaseInput {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfReleaseInput.copyWith(...)` or `instanceOfReleaseInput.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ReleaseInputCWProxy get copyWith => _$ReleaseInputCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReleaseInput _$ReleaseInputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ReleaseInput', json, ($checkedConvert) {
      final val = ReleaseInput(
        note: $checkedConvert('note', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$ReleaseInputToJson(ReleaseInput instance) =>
    <String, dynamic>{'note': ?instance.note};
