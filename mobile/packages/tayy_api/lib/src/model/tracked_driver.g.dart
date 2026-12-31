// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tracked_driver.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$TrackedDriverCWProxy {
  TrackedDriver firstName(String firstName);

  TrackedDriver vehicle(String vehicle);

  TrackedDriver phone(String phone);

  TrackedDriver photoUrl(String? photoUrl);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `TrackedDriver(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// TrackedDriver(...).copyWith(id: 12, name: "My name")
  /// ```
  TrackedDriver call({
    String firstName,
    String vehicle,
    String phone,
    String? photoUrl,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfTrackedDriver.copyWith(...)` or call `instanceOfTrackedDriver.copyWith.fieldName(value)` for a single field.
class _$TrackedDriverCWProxyImpl implements _$TrackedDriverCWProxy {
  const _$TrackedDriverCWProxyImpl(this._value);

  final TrackedDriver _value;

  @override
  TrackedDriver firstName(String firstName) => call(firstName: firstName);

  @override
  TrackedDriver vehicle(String vehicle) => call(vehicle: vehicle);

  @override
  TrackedDriver phone(String phone) => call(phone: phone);

  @override
  TrackedDriver photoUrl(String? photoUrl) => call(photoUrl: photoUrl);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `TrackedDriver(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// TrackedDriver(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  TrackedDriver call({
    Object? firstName = const $CopyWithPlaceholder(),
    Object? vehicle = const $CopyWithPlaceholder(),
    Object? phone = const $CopyWithPlaceholder(),
    Object? photoUrl = const $CopyWithPlaceholder(),
  }) {
    return TrackedDriver(
      firstName: firstName == const $CopyWithPlaceholder() || firstName == null
          ? _value.firstName
          // ignore: cast_nullable_to_non_nullable
          : firstName as String,
      vehicle: vehicle == const $CopyWithPlaceholder() || vehicle == null
          ? _value.vehicle
          // ignore: cast_nullable_to_non_nullable
          : vehicle as String,
      phone: phone == const $CopyWithPlaceholder() || phone == null
          ? _value.phone
          // ignore: cast_nullable_to_non_nullable
          : phone as String,
      photoUrl: photoUrl == const $CopyWithPlaceholder()
          ? _value.photoUrl
          // ignore: cast_nullable_to_non_nullable
          : photoUrl as String?,
    );
  }
}

extension $TrackedDriverCopyWith on TrackedDriver {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfTrackedDriver.copyWith(...)` or `instanceOfTrackedDriver.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$TrackedDriverCWProxy get copyWith => _$TrackedDriverCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TrackedDriver _$TrackedDriverFromJson(Map<String, dynamic> json) =>
    $checkedCreate('TrackedDriver', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['firstName', 'vehicle', 'phone', 'photoUrl'],
      );
      final val = TrackedDriver(
        firstName: $checkedConvert('firstName', (v) => v as String),
        vehicle: $checkedConvert('vehicle', (v) => v as String),
        phone: $checkedConvert('phone', (v) => v as String),
        photoUrl: $checkedConvert('photoUrl', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$TrackedDriverToJson(TrackedDriver instance) =>
    <String, dynamic>{
      'firstName': instance.firstName,
      'vehicle': instance.vehicle,
      'phone': instance.phone,
      'photoUrl': instance.photoUrl,
    };
