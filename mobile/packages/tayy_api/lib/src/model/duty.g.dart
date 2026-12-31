// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'duty.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DutyCWProxy {
  Duty onDuty(bool onDuty);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Duty(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Duty(...).copyWith(id: 12, name: "My name")
  /// ```
  Duty call({bool onDuty});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfDuty.copyWith(...)` or call `instanceOfDuty.copyWith.fieldName(value)` for a single field.
class _$DutyCWProxyImpl implements _$DutyCWProxy {
  const _$DutyCWProxyImpl(this._value);

  final Duty _value;

  @override
  Duty onDuty(bool onDuty) => call(onDuty: onDuty);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Duty(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Duty(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  Duty call({Object? onDuty = const $CopyWithPlaceholder()}) {
    return Duty(
      onDuty: onDuty == const $CopyWithPlaceholder() || onDuty == null
          ? _value.onDuty
          // ignore: cast_nullable_to_non_nullable
          : onDuty as bool,
    );
  }
}

extension $DutyCopyWith on Duty {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfDuty.copyWith(...)` or `instanceOfDuty.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DutyCWProxy get copyWith => _$DutyCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Duty _$DutyFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Duty', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['onDuty']);
      final val = Duty(onDuty: $checkedConvert('onDuty', (v) => v as bool));
      return val;
    });

Map<String, dynamic> _$DutyToJson(Duty instance) => <String, dynamic>{
  'onDuty': instance.onDuty,
};
