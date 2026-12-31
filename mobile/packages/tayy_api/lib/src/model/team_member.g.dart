// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'team_member.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$TeamMemberCWProxy {
  TeamMember id(String id);

  TeamMember fullName(String fullName);

  TeamMember email(String email);

  TeamMember role(TeamMemberRoleEnum role);

  TeamMember status(TeamMemberStatusEnum status);

  TeamMember lastSeenAt(DateTime? lastSeenAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `TeamMember(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// TeamMember(...).copyWith(id: 12, name: "My name")
  /// ```
  TeamMember call({
    String id,
    String fullName,
    String email,
    TeamMemberRoleEnum role,
    TeamMemberStatusEnum status,
    DateTime? lastSeenAt,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfTeamMember.copyWith(...)` or call `instanceOfTeamMember.copyWith.fieldName(value)` for a single field.
class _$TeamMemberCWProxyImpl implements _$TeamMemberCWProxy {
  const _$TeamMemberCWProxyImpl(this._value);

  final TeamMember _value;

  @override
  TeamMember id(String id) => call(id: id);

  @override
  TeamMember fullName(String fullName) => call(fullName: fullName);

  @override
  TeamMember email(String email) => call(email: email);

  @override
  TeamMember role(TeamMemberRoleEnum role) => call(role: role);

  @override
  TeamMember status(TeamMemberStatusEnum status) => call(status: status);

  @override
  TeamMember lastSeenAt(DateTime? lastSeenAt) => call(lastSeenAt: lastSeenAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `TeamMember(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// TeamMember(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  TeamMember call({
    Object? id = const $CopyWithPlaceholder(),
    Object? fullName = const $CopyWithPlaceholder(),
    Object? email = const $CopyWithPlaceholder(),
    Object? role = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? lastSeenAt = const $CopyWithPlaceholder(),
  }) {
    return TeamMember(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      fullName: fullName == const $CopyWithPlaceholder() || fullName == null
          ? _value.fullName
          // ignore: cast_nullable_to_non_nullable
          : fullName as String,
      email: email == const $CopyWithPlaceholder() || email == null
          ? _value.email
          // ignore: cast_nullable_to_non_nullable
          : email as String,
      role: role == const $CopyWithPlaceholder() || role == null
          ? _value.role
          // ignore: cast_nullable_to_non_nullable
          : role as TeamMemberRoleEnum,
      status: status == const $CopyWithPlaceholder() || status == null
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as TeamMemberStatusEnum,
      lastSeenAt: lastSeenAt == const $CopyWithPlaceholder()
          ? _value.lastSeenAt
          // ignore: cast_nullable_to_non_nullable
          : lastSeenAt as DateTime?,
    );
  }
}

extension $TeamMemberCopyWith on TeamMember {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfTeamMember.copyWith(...)` or `instanceOfTeamMember.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$TeamMemberCWProxy get copyWith => _$TeamMemberCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TeamMember _$TeamMemberFromJson(Map<String, dynamic> json) =>
    $checkedCreate('TeamMember', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'fullName',
          'email',
          'role',
          'status',
          'lastSeenAt',
        ],
      );
      final val = TeamMember(
        id: $checkedConvert('id', (v) => v as String),
        fullName: $checkedConvert('fullName', (v) => v as String),
        email: $checkedConvert('email', (v) => v as String),
        role: $checkedConvert(
          'role',
          (v) => $enumDecode(
            _$TeamMemberRoleEnumEnumMap,
            v,
            unknownValue: TeamMemberRoleEnum.unknownDefaultOpenApi,
          ),
        ),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(
            _$TeamMemberStatusEnumEnumMap,
            v,
            unknownValue: TeamMemberStatusEnum.unknownDefaultOpenApi,
          ),
        ),
        lastSeenAt: $checkedConvert(
          'lastSeenAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$TeamMemberToJson(TeamMember instance) =>
    <String, dynamic>{
      'id': instance.id,
      'fullName': instance.fullName,
      'email': instance.email,
      'role': _$TeamMemberRoleEnumEnumMap[instance.role]!,
      'status': _$TeamMemberStatusEnumEnumMap[instance.status]!,
      'lastSeenAt': instance.lastSeenAt?.toIso8601String(),
    };

const _$TeamMemberRoleEnumEnumMap = {
  TeamMemberRoleEnum.owner: 'owner',
  TeamMemberRoleEnum.dispatcher: 'dispatcher',
  TeamMemberRoleEnum.support: 'support',
  TeamMemberRoleEnum.finance: 'finance',
  TeamMemberRoleEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$TeamMemberStatusEnumEnumMap = {
  TeamMemberStatusEnum.active: 'active',
  TeamMemberStatusEnum.blocked: 'blocked',
  TeamMemberStatusEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
