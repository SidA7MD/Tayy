// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'staff_input.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$StaffInputCWProxy {
  StaffInput fullName(String fullName);

  StaffInput phone(String phone);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `StaffInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// StaffInput(...).copyWith(id: 12, name: "My name")
  /// ```
  StaffInput call({String fullName, String phone});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfStaffInput.copyWith(...)` or call `instanceOfStaffInput.copyWith.fieldName(value)` for a single field.
class _$StaffInputCWProxyImpl implements _$StaffInputCWProxy {
  const _$StaffInputCWProxyImpl(this._value);

  final StaffInput _value;

  @override
  StaffInput fullName(String fullName) => call(fullName: fullName);

  @override
  StaffInput phone(String phone) => call(phone: phone);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `StaffInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// StaffInput(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  StaffInput call({
    Object? fullName = const $CopyWithPlaceholder(),
    Object? phone = const $CopyWithPlaceholder(),
  }) {
    return StaffInput(
      fullName: fullName == const $CopyWithPlaceholder() || fullName == null
          ? _value.fullName
          // ignore: cast_nullable_to_non_nullable
          : fullName as String,
      phone: phone == const $CopyWithPlaceholder() || phone == null
          ? _value.phone
          // ignore: cast_nullable_to_non_nullable
          : phone as String,
    );
  }
}

extension $StaffInputCopyWith on StaffInput {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfStaffInput.copyWith(...)` or `instanceOfStaffInput.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$StaffInputCWProxy get copyWith => _$StaffInputCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StaffInput _$StaffInputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('StaffInput', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['fullName', 'phone']);
      final val = StaffInput(
        fullName: $checkedConvert('fullName', (v) => v as String),
        phone: $checkedConvert('phone', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$StaffInputToJson(StaffInput instance) =>
    <String, dynamic>{'fullName': instance.fullName, 'phone': instance.phone};
