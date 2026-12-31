// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'issue.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$IssueCWProxy {
  Issue id(String id);

  Issue number(int number);

  Issue orderCode(String orderCode);

  Issue type(String type);

  Issue status(IssueStatusEnum status);

  Issue resolution(String? resolution);

  Issue refundAmount(int? refundAmount);

  Issue createdAt(DateTime createdAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Issue(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Issue(...).copyWith(id: 12, name: "My name")
  /// ```
  Issue call({
    String id,
    int number,
    String orderCode,
    String type,
    IssueStatusEnum status,
    String? resolution,
    int? refundAmount,
    DateTime createdAt,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfIssue.copyWith(...)` or call `instanceOfIssue.copyWith.fieldName(value)` for a single field.
class _$IssueCWProxyImpl implements _$IssueCWProxy {
  const _$IssueCWProxyImpl(this._value);

  final Issue _value;

  @override
  Issue id(String id) => call(id: id);

  @override
  Issue number(int number) => call(number: number);

  @override
  Issue orderCode(String orderCode) => call(orderCode: orderCode);

  @override
  Issue type(String type) => call(type: type);

  @override
  Issue status(IssueStatusEnum status) => call(status: status);

  @override
  Issue resolution(String? resolution) => call(resolution: resolution);

  @override
  Issue refundAmount(int? refundAmount) => call(refundAmount: refundAmount);

  @override
  Issue createdAt(DateTime createdAt) => call(createdAt: createdAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Issue(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Issue(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  Issue call({
    Object? id = const $CopyWithPlaceholder(),
    Object? number = const $CopyWithPlaceholder(),
    Object? orderCode = const $CopyWithPlaceholder(),
    Object? type = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? resolution = const $CopyWithPlaceholder(),
    Object? refundAmount = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
  }) {
    return Issue(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      number: number == const $CopyWithPlaceholder() || number == null
          ? _value.number
          // ignore: cast_nullable_to_non_nullable
          : number as int,
      orderCode: orderCode == const $CopyWithPlaceholder() || orderCode == null
          ? _value.orderCode
          // ignore: cast_nullable_to_non_nullable
          : orderCode as String,
      type: type == const $CopyWithPlaceholder() || type == null
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as String,
      status: status == const $CopyWithPlaceholder() || status == null
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as IssueStatusEnum,
      resolution: resolution == const $CopyWithPlaceholder()
          ? _value.resolution
          // ignore: cast_nullable_to_non_nullable
          : resolution as String?,
      refundAmount: refundAmount == const $CopyWithPlaceholder()
          ? _value.refundAmount
          // ignore: cast_nullable_to_non_nullable
          : refundAmount as int?,
      createdAt: createdAt == const $CopyWithPlaceholder() || createdAt == null
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
    );
  }
}

extension $IssueCopyWith on Issue {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfIssue.copyWith(...)` or `instanceOfIssue.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$IssueCWProxy get copyWith => _$IssueCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Issue _$IssueFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('Issue', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'number',
      'orderCode',
      'type',
      'status',
      'resolution',
      'refundAmount',
      'createdAt',
    ],
  );
  final val = Issue(
    id: $checkedConvert('id', (v) => v as String),
    number: $checkedConvert('number', (v) => (v as num).toInt()),
    orderCode: $checkedConvert('orderCode', (v) => v as String),
    type: $checkedConvert('type', (v) => v as String),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(
        _$IssueStatusEnumEnumMap,
        v,
        unknownValue: IssueStatusEnum.unknownDefaultOpenApi,
      ),
    ),
    resolution: $checkedConvert('resolution', (v) => v as String?),
    refundAmount: $checkedConvert('refundAmount', (v) => (v as num?)?.toInt()),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$IssueToJson(Issue instance) => <String, dynamic>{
  'id': instance.id,
  'number': instance.number,
  'orderCode': instance.orderCode,
  'type': instance.type,
  'status': _$IssueStatusEnumEnumMap[instance.status]!,
  'resolution': instance.resolution,
  'refundAmount': instance.refundAmount,
  'createdAt': instance.createdAt.toIso8601String(),
};

const _$IssueStatusEnumEnumMap = {
  IssueStatusEnum.open: 'open',
  IssueStatusEnum.inProgress: 'in_progress',
  IssueStatusEnum.resolved: 'resolved',
  IssueStatusEnum.rejected: 'rejected',
  IssueStatusEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
