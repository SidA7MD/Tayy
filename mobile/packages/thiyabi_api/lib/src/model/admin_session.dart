//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_session.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminSession {
  /// Returns a new [AdminSession] instance.
  AdminSession({
    required this.userId,

    required this.fullName,

    required this.role,

    required this.permissions,

    required this.csrfToken,
  });

  @JsonKey(name: r'userId', required: true, includeIfNull: false)
  final String userId;

  @JsonKey(name: r'fullName', required: true, includeIfNull: false)
  final String fullName;

  @JsonKey(
    name: r'role',
    required: true,
    includeIfNull: false,
    unknownEnumValue: AdminSessionRoleEnum.unknownDefaultOpenApi,
  )
  final AdminSessionRoleEnum role;

  @JsonKey(name: r'permissions', required: true, includeIfNull: false)
  final List<String> permissions;

  @JsonKey(name: r'csrfToken', required: true, includeIfNull: false)
  final String csrfToken;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminSession &&
          other.userId == userId &&
          other.fullName == fullName &&
          other.role == role &&
          other.permissions == permissions &&
          other.csrfToken == csrfToken;

  @override
  int get hashCode =>
      userId.hashCode +
      fullName.hashCode +
      role.hashCode +
      permissions.hashCode +
      csrfToken.hashCode;

  factory AdminSession.fromJson(Map<String, dynamic> json) =>
      _$AdminSessionFromJson(json);

  Map<String, dynamic> toJson() => _$AdminSessionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AdminSessionRoleEnum {
  @JsonValue(r'owner')
  owner(r'owner'),
  @JsonValue(r'dispatcher')
  dispatcher(r'dispatcher'),
  @JsonValue(r'support')
  support(r'support'),
  @JsonValue(r'finance')
  finance(r'finance'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const AdminSessionRoleEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
