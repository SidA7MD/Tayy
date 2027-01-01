// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'laundry_user.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LaundryUserCWProxy {
  LaundryUser id(String id);

  LaundryUser fullName(String fullName);

  LaundryUser phone(String phone);

  LaundryUser mustChangePin(bool mustChangePin);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `LaundryUser(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// LaundryUser(...).copyWith(id: 12, name: "My name")
  /// ```
  LaundryUser call({
    String id,
    String fullName,
    String phone,
    bool mustChangePin,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfLaundryUser.copyWith(...)` or call `instanceOfLaundryUser.copyWith.fieldName(value)` for a single field.
class _$LaundryUserCWProxyImpl implements _$LaundryUserCWProxy {
  const _$LaundryUserCWProxyImpl(this._value);

  final LaundryUser _value;

  @override
  LaundryUser id(String id) => call(id: id);

  @override
  LaundryUser fullName(String fullName) => call(fullName: fullName);

  @override
  LaundryUser phone(String phone) => call(phone: phone);

  @override
  LaundryUser mustChangePin(bool mustChangePin) =>
      call(mustChangePin: mustChangePin);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `LaundryUser(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// LaundryUser(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  LaundryUser call({
    Object? id = const $CopyWithPlaceholder(),
    Object? fullName = const $CopyWithPlaceholder(),
    Object? phone = const $CopyWithPlaceholder(),
    Object? mustChangePin = const $CopyWithPlaceholder(),
  }) {
    return LaundryUser(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      fullName: fullName == const $CopyWithPlaceholder() || fullName == null
          ? _value.fullName
          // ignore: cast_nullable_to_non_nullable
          : fullName as String,
      phone: phone == const $CopyWithPlaceholder() || phone == null
          ? _value.phone
          // ignore: cast_nullable_to_non_nullable
          : phone as String,
      mustChangePin:
          mustChangePin == const $CopyWithPlaceholder() || mustChangePin == null
          ? _value.mustChangePin
          // ignore: cast_nullable_to_non_nullable
          : mustChangePin as bool,
    );
  }
}

extension $LaundryUserCopyWith on LaundryUser {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfLaundryUser.copyWith(...)` or `instanceOfLaundryUser.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LaundryUserCWProxy get copyWith => _$LaundryUserCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LaundryUser _$LaundryUserFromJson(Map<String, dynamic> json) =>
    $checkedCreate('LaundryUser', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['id', 'fullName', 'phone', 'mustChangePin'],
      );
      final val = LaundryUser(
        id: $checkedConvert('id', (v) => v as String),
        fullName: $checkedConvert('fullName', (v) => v as String),
        phone: $checkedConvert('phone', (v) => v as String),
        mustChangePin: $checkedConvert('mustChangePin', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$LaundryUserToJson(LaundryUser instance) =>
    <String, dynamic>{
      'id': instance.id,
      'fullName': instance.fullName,
      'phone': instance.phone,
      'mustChangePin': instance.mustChangePin,
    };
