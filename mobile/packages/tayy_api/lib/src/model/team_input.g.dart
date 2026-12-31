// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'team_input.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$TeamInputCWProxy {
  TeamInput fullName(String fullName);

  TeamInput email(String email);

  TeamInput role(TeamInputRoleEnum role);

  TeamInput status(TeamInputStatusEnum? status);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `TeamInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// TeamInput(...).copyWith(id: 12, name: "My name")
  /// ```
  TeamInput call({
    String fullName,
    String email,
    TeamInputRoleEnum role,
    TeamInputStatusEnum? status,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfTeamInput.copyWith(...)` or call `instanceOfTeamInput.copyWith.fieldName(value)` for a single field.
class _$TeamInputCWProxyImpl implements _$TeamInputCWProxy {
  const _$TeamInputCWProxyImpl(this._value);

  final TeamInput _value;

  @override
  TeamInput fullName(String fullName) => call(fullName: fullName);

  @override
  TeamInput email(String email) => call(email: email);

  @override
  TeamInput role(TeamInputRoleEnum role) => call(role: role);

  @override
  TeamInput status(TeamInputStatusEnum? status) => call(status: status);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `TeamInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// TeamInput(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  TeamInput call({
    Object? fullName = const $CopyWithPlaceholder(),
    Object? email = const $CopyWithPlaceholder(),
    Object? role = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
  }) {
    return TeamInput(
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
          : role as TeamInputRoleEnum,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as TeamInputStatusEnum?,
    );
  }
}

extension $TeamInputCopyWith on TeamInput {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfTeamInput.copyWith(...)` or `instanceOfTeamInput.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$TeamInputCWProxy get copyWith => _$TeamInputCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TeamInput _$TeamInputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('TeamInput', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['fullName', 'email', 'role']);
      final val = TeamInput(
        fullName: $checkedConvert('fullName', (v) => v as String),
        email: $checkedConvert('email', (v) => v as String),
        role: $checkedConvert(
          'role',
          (v) => $enumDecode(
            _$TeamInputRoleEnumEnumMap,
            v,
            unknownValue: TeamInputRoleEnum.unknownDefaultOpenApi,
          ),
        ),
        status: $checkedConvert(
          'status',
          (v) => $enumDecodeNullable(
            _$TeamInputStatusEnumEnumMap,
            v,
            unknownValue: TeamInputStatusEnum.unknownDefaultOpenApi,
          ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$TeamInputToJson(TeamInput instance) => <String, dynamic>{
  'fullName': instance.fullName,
  'email': instance.email,
  'role': _$TeamInputRoleEnumEnumMap[instance.role]!,
  'status': ?_$TeamInputStatusEnumEnumMap[instance.status],
};

const _$TeamInputRoleEnumEnumMap = {
  TeamInputRoleEnum.owner: 'owner',
  TeamInputRoleEnum.dispatcher: 'dispatcher',
  TeamInputRoleEnum.support: 'support',
  TeamInputRoleEnum.finance: 'finance',
  TeamInputRoleEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$TeamInputStatusEnumEnumMap = {
  TeamInputStatusEnum.active: 'active',
  TeamInputStatusEnum.blocked: 'blocked',
  TeamInputStatusEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
