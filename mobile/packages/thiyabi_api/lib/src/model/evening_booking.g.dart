// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'evening_booking.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$EveningBookingCWProxy {
  EveningBooking open(bool open);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `EveningBooking(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// EveningBooking(...).copyWith(id: 12, name: "My name")
  /// ```
  EveningBooking call({bool open});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfEveningBooking.copyWith(...)` or call `instanceOfEveningBooking.copyWith.fieldName(value)` for a single field.
class _$EveningBookingCWProxyImpl implements _$EveningBookingCWProxy {
  const _$EveningBookingCWProxyImpl(this._value);

  final EveningBooking _value;

  @override
  EveningBooking open(bool open) => call(open: open);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `EveningBooking(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// EveningBooking(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  EveningBooking call({Object? open = const $CopyWithPlaceholder()}) {
    return EveningBooking(
      open: open == const $CopyWithPlaceholder() || open == null
          ? _value.open
          // ignore: cast_nullable_to_non_nullable
          : open as bool,
    );
  }
}

extension $EveningBookingCopyWith on EveningBooking {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfEveningBooking.copyWith(...)` or `instanceOfEveningBooking.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$EveningBookingCWProxy get copyWith => _$EveningBookingCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EveningBooking _$EveningBookingFromJson(Map<String, dynamic> json) =>
    $checkedCreate('EveningBooking', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['open']);
      final val = EveningBooking(
        open: $checkedConvert('open', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$EveningBookingToJson(EveningBooking instance) =>
    <String, dynamic>{'open': instance.open};
