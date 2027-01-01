// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'availability.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AvailabilityCWProxy {
  Availability acceptingJobs(bool acceptingJobs);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Availability(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Availability(...).copyWith(id: 12, name: "My name")
  /// ```
  Availability call({bool acceptingJobs});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAvailability.copyWith(...)` or call `instanceOfAvailability.copyWith.fieldName(value)` for a single field.
class _$AvailabilityCWProxyImpl implements _$AvailabilityCWProxy {
  const _$AvailabilityCWProxyImpl(this._value);

  final Availability _value;

  @override
  Availability acceptingJobs(bool acceptingJobs) =>
      call(acceptingJobs: acceptingJobs);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Availability(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Availability(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  Availability call({Object? acceptingJobs = const $CopyWithPlaceholder()}) {
    return Availability(
      acceptingJobs:
          acceptingJobs == const $CopyWithPlaceholder() || acceptingJobs == null
          ? _value.acceptingJobs
          // ignore: cast_nullable_to_non_nullable
          : acceptingJobs as bool,
    );
  }
}

extension $AvailabilityCopyWith on Availability {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAvailability.copyWith(...)` or `instanceOfAvailability.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AvailabilityCWProxy get copyWith => _$AvailabilityCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Availability _$AvailabilityFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Availability', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['acceptingJobs']);
      final val = Availability(
        acceptingJobs: $checkedConvert('acceptingJobs', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$AvailabilityToJson(Availability instance) =>
    <String, dynamic>{'acceptingJobs': instance.acceptingJobs};
