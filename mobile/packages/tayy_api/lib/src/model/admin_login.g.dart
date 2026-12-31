// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_login.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminLoginCWProxy {
  AdminLogin email(String email);

  AdminLogin password(String password);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminLogin(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminLogin(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminLogin call({String email, String password});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminLogin.copyWith(...)` or call `instanceOfAdminLogin.copyWith.fieldName(value)` for a single field.
class _$AdminLoginCWProxyImpl implements _$AdminLoginCWProxy {
  const _$AdminLoginCWProxyImpl(this._value);

  final AdminLogin _value;

  @override
  AdminLogin email(String email) => call(email: email);

  @override
  AdminLogin password(String password) => call(password: password);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminLogin(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminLogin(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminLogin call({
    Object? email = const $CopyWithPlaceholder(),
    Object? password = const $CopyWithPlaceholder(),
  }) {
    return AdminLogin(
      email: email == const $CopyWithPlaceholder() || email == null
          ? _value.email
          // ignore: cast_nullable_to_non_nullable
          : email as String,
      password: password == const $CopyWithPlaceholder() || password == null
          ? _value.password
          // ignore: cast_nullable_to_non_nullable
          : password as String,
    );
  }
}

extension $AdminLoginCopyWith on AdminLogin {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminLogin.copyWith(...)` or `instanceOfAdminLogin.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminLoginCWProxy get copyWith => _$AdminLoginCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminLogin _$AdminLoginFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminLogin', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['email', 'password']);
      final val = AdminLogin(
        email: $checkedConvert('email', (v) => v as String),
        password: $checkedConvert('password', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$AdminLoginToJson(AdminLogin instance) =>
    <String, dynamic>{'email': instance.email, 'password': instance.password};
