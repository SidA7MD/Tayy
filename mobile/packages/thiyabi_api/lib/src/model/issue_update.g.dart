// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'issue_update.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$IssueUpdateCWProxy {
  IssueUpdate status(IssueUpdateStatusEnum? status);

  IssueUpdate assignedTo(String? assignedTo);

  IssueUpdate blocksOrder(bool? blocksOrder);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `IssueUpdate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// IssueUpdate(...).copyWith(id: 12, name: "My name")
  /// ```
  IssueUpdate call({
    IssueUpdateStatusEnum? status,
    String? assignedTo,
    bool? blocksOrder,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfIssueUpdate.copyWith(...)` or call `instanceOfIssueUpdate.copyWith.fieldName(value)` for a single field.
class _$IssueUpdateCWProxyImpl implements _$IssueUpdateCWProxy {
  const _$IssueUpdateCWProxyImpl(this._value);

  final IssueUpdate _value;

  @override
  IssueUpdate status(IssueUpdateStatusEnum? status) => call(status: status);

  @override
  IssueUpdate assignedTo(String? assignedTo) => call(assignedTo: assignedTo);

  @override
  IssueUpdate blocksOrder(bool? blocksOrder) => call(blocksOrder: blocksOrder);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `IssueUpdate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// IssueUpdate(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  IssueUpdate call({
    Object? status = const $CopyWithPlaceholder(),
    Object? assignedTo = const $CopyWithPlaceholder(),
    Object? blocksOrder = const $CopyWithPlaceholder(),
  }) {
    return IssueUpdate(
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as IssueUpdateStatusEnum?,
      assignedTo: assignedTo == const $CopyWithPlaceholder()
          ? _value.assignedTo
          // ignore: cast_nullable_to_non_nullable
          : assignedTo as String?,
      blocksOrder: blocksOrder == const $CopyWithPlaceholder()
          ? _value.blocksOrder
          // ignore: cast_nullable_to_non_nullable
          : blocksOrder as bool?,
    );
  }
}

extension $IssueUpdateCopyWith on IssueUpdate {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfIssueUpdate.copyWith(...)` or `instanceOfIssueUpdate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$IssueUpdateCWProxy get copyWith => _$IssueUpdateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

IssueUpdate _$IssueUpdateFromJson(Map<String, dynamic> json) =>
    $checkedCreate('IssueUpdate', json, ($checkedConvert) {
      final val = IssueUpdate(
        status: $checkedConvert(
          'status',
          (v) => $enumDecodeNullable(
            _$IssueUpdateStatusEnumEnumMap,
            v,
            unknownValue: IssueUpdateStatusEnum.unknownDefaultOpenApi,
          ),
        ),
        assignedTo: $checkedConvert('assignedTo', (v) => v as String?),
        blocksOrder: $checkedConvert('blocksOrder', (v) => v as bool?),
      );
      return val;
    });

Map<String, dynamic> _$IssueUpdateToJson(IssueUpdate instance) =>
    <String, dynamic>{
      'status': ?_$IssueUpdateStatusEnumEnumMap[instance.status],
      'assignedTo': ?instance.assignedTo,
      'blocksOrder': ?instance.blocksOrder,
    };

const _$IssueUpdateStatusEnumEnumMap = {
  IssueUpdateStatusEnum.open: 'open',
  IssueUpdateStatusEnum.inProgress: 'in_progress',
  IssueUpdateStatusEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
