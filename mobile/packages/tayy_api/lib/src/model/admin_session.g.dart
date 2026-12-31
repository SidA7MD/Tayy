// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_session.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminSessionCWProxy {
  AdminSession userId(String userId);

  AdminSession fullName(String fullName);

  AdminSession role(AdminSessionRoleEnum role);

  AdminSession permissions(List<String> permissions);

  AdminSession csrfToken(String csrfToken);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminSession(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminSession(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminSession call({
    String userId,
    String fullName,
    AdminSessionRoleEnum role,
    List<String> permissions,
    String csrfToken,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminSession.copyWith(...)` or call `instanceOfAdminSession.copyWith.fieldName(value)` for a single field.
class _$AdminSessionCWProxyImpl implements _$AdminSessionCWProxy {
  const _$AdminSessionCWProxyImpl(this._value);

  final AdminSession _value;

  @override
  AdminSession userId(String userId) => call(userId: userId);

  @override
  AdminSession fullName(String fullName) => call(fullName: fullName);

  @override
  AdminSession role(AdminSessionRoleEnum role) => call(role: role);

  @override
  AdminSession permissions(List<String> permissions) =>
      call(permissions: permissions);

  @override
  AdminSession csrfToken(String csrfToken) => call(csrfToken: csrfToken);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminSession(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminSession(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminSession call({
    Object? userId = const $CopyWithPlaceholder(),
    Object? fullName = const $CopyWithPlaceholder(),
    Object? role = const $CopyWithPlaceholder(),
    Object? permissions = const $CopyWithPlaceholder(),
    Object? csrfToken = const $CopyWithPlaceholder(),
  }) {
    return AdminSession(
      userId: userId == const $CopyWithPlaceholder() || userId == null
          ? _value.userId
          // ignore: cast_nullable_to_non_nullable
          : userId as String,
      fullName: fullName == const $CopyWithPlaceholder() || fullName == null
          ? _value.fullName
          // ignore: cast_nullable_to_non_nullable
          : fullName as String,
      role: role == const $CopyWithPlaceholder() || role == null
          ? _value.role
          // ignore: cast_nullable_to_non_nullable
          : role as AdminSessionRoleEnum,
      permissions:
          permissions == const $CopyWithPlaceholder() || permissions == null
          ? _value.permissions
          // ignore: cast_nullable_to_non_nullable
          : permissions as List<String>,
      csrfToken: csrfToken == const $CopyWithPlaceholder() || csrfToken == null
          ? _value.csrfToken
          // ignore: cast_nullable_to_non_nullable
          : csrfToken as String,
    );
  }
}

extension $AdminSessionCopyWith on AdminSession {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminSession.copyWith(...)` or `instanceOfAdminSession.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminSessionCWProxy get copyWith => _$AdminSessionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminSession _$AdminSessionFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminSession', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'userId',
          'fullName',
          'role',
          'permissions',
          'csrfToken',
        ],
      );
      final val = AdminSession(
        userId: $checkedConvert('userId', (v) => v as String),
        fullName: $checkedConvert('fullName', (v) => v as String),
        role: $checkedConvert(
          'role',
          (v) => $enumDecode(
            _$AdminSessionRoleEnumEnumMap,
            v,
            unknownValue: AdminSessionRoleEnum.unknownDefaultOpenApi,
          ),
        ),
        permissions: $checkedConvert(
          'permissions',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
        csrfToken: $checkedConvert('csrfToken', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$AdminSessionToJson(AdminSession instance) =>
    <String, dynamic>{
      'userId': instance.userId,
      'fullName': instance.fullName,
      'role': _$AdminSessionRoleEnumEnumMap[instance.role]!,
      'permissions': instance.permissions,
      'csrfToken': instance.csrfToken,
    };

const _$AdminSessionRoleEnumEnumMap = {
  AdminSessionRoleEnum.owner: 'owner',
  AdminSessionRoleEnum.dispatcher: 'dispatcher',
  AdminSessionRoleEnum.support: 'support',
  AdminSessionRoleEnum.finance: 'finance',
  AdminSessionRoleEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
