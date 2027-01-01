//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'team_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TeamInput {
  /// Returns a new [TeamInput] instance.
  TeamInput({
    required this.fullName,

    required this.email,

    required this.role,

    this.status,
  });

  @JsonKey(name: r'fullName', required: true, includeIfNull: false)
  final String fullName;

  @JsonKey(name: r'email', required: true, includeIfNull: false)
  final String email;

  @JsonKey(
    name: r'role',
    required: true,
    includeIfNull: false,
    unknownEnumValue: TeamInputRoleEnum.unknownDefaultOpenApi,
  )
  final TeamInputRoleEnum role;

  @JsonKey(
    name: r'status',
    required: false,
    includeIfNull: false,
    unknownEnumValue: TeamInputStatusEnum.unknownDefaultOpenApi,
  )
  final TeamInputStatusEnum? status;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TeamInput &&
          other.fullName == fullName &&
          other.email == email &&
          other.role == role &&
          other.status == status;

  @override
  int get hashCode =>
      fullName.hashCode + email.hashCode + role.hashCode + status.hashCode;

  factory TeamInput.fromJson(Map<String, dynamic> json) =>
      _$TeamInputFromJson(json);

  Map<String, dynamic> toJson() => _$TeamInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum TeamInputRoleEnum {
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

  const TeamInputRoleEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum TeamInputStatusEnum {
  @JsonValue(r'active')
  active(r'active'),
  @JsonValue(r'blocked')
  blocked(r'blocked'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const TeamInputStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
