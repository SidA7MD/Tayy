//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'team_member.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TeamMember {
  /// Returns a new [TeamMember] instance.
  TeamMember({
    required this.id,

    required this.fullName,

    required this.email,

    required this.role,

    required this.status,

    required this.lastSeenAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'fullName', required: true, includeIfNull: false)
  final String fullName;

  @JsonKey(name: r'email', required: true, includeIfNull: false)
  final String email;

  @JsonKey(
    name: r'role',
    required: true,
    includeIfNull: false,
    unknownEnumValue: TeamMemberRoleEnum.unknownDefaultOpenApi,
  )
  final TeamMemberRoleEnum role;

  @JsonKey(
    name: r'status',
    required: true,
    includeIfNull: false,
    unknownEnumValue: TeamMemberStatusEnum.unknownDefaultOpenApi,
  )
  final TeamMemberStatusEnum status;

  @JsonKey(name: r'lastSeenAt', required: true, includeIfNull: true)
  final DateTime? lastSeenAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TeamMember &&
          other.id == id &&
          other.fullName == fullName &&
          other.email == email &&
          other.role == role &&
          other.status == status &&
          other.lastSeenAt == lastSeenAt;

  @override
  int get hashCode =>
      id.hashCode +
      fullName.hashCode +
      email.hashCode +
      role.hashCode +
      status.hashCode +
      (lastSeenAt == null ? 0 : lastSeenAt.hashCode);

  factory TeamMember.fromJson(Map<String, dynamic> json) =>
      _$TeamMemberFromJson(json);

  Map<String, dynamic> toJson() => _$TeamMemberToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum TeamMemberRoleEnum {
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

  const TeamMemberRoleEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum TeamMemberStatusEnum {
  @JsonValue(r'active')
  active(r'active'),
  @JsonValue(r'blocked')
  blocked(r'blocked'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const TeamMemberStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
