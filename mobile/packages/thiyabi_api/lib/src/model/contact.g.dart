// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'contact.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ContactCWProxy {
  Contact name(String name);

  Contact phone(String? phone);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Contact(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Contact(...).copyWith(id: 12, name: "My name")
  /// ```
  Contact call({String name, String? phone});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfContact.copyWith(...)` or call `instanceOfContact.copyWith.fieldName(value)` for a single field.
class _$ContactCWProxyImpl implements _$ContactCWProxy {
  const _$ContactCWProxyImpl(this._value);

  final Contact _value;

  @override
  Contact name(String name) => call(name: name);

  @override
  Contact phone(String? phone) => call(phone: phone);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Contact(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Contact(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  Contact call({
    Object? name = const $CopyWithPlaceholder(),
    Object? phone = const $CopyWithPlaceholder(),
  }) {
    return Contact(
      name: name == const $CopyWithPlaceholder() || name == null
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      phone: phone == const $CopyWithPlaceholder()
          ? _value.phone
          // ignore: cast_nullable_to_non_nullable
          : phone as String?,
    );
  }
}

extension $ContactCopyWith on Contact {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfContact.copyWith(...)` or `instanceOfContact.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ContactCWProxy get copyWith => _$ContactCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Contact _$ContactFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Contact', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['name', 'phone']);
      final val = Contact(
        name: $checkedConvert('name', (v) => v as String),
        phone: $checkedConvert('phone', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$ContactToJson(Contact instance) => <String, dynamic>{
  'name': instance.name,
  'phone': instance.phone,
};
