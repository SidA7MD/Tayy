// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_issue.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminIssueCWProxy {
  AdminIssue id(String id);

  AdminIssue number(int number);

  AdminIssue order(AdminOrderRow order);

  AdminIssue source_(AdminIssueSource_Enum source_);

  AdminIssue type(String type);

  AdminIssue description(String? description);

  AdminIssue pieces(int? pieces);

  AdminIssue photos(List<String> photos);

  AdminIssue blocksOrder(bool blocksOrder);

  AdminIssue status(AdminIssueStatusEnum status);

  AdminIssue assignedTo(String? assignedTo);

  AdminIssue createdAt(DateTime createdAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminIssue(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminIssue(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminIssue call({
    String id,
    int number,
    AdminOrderRow order,
    AdminIssueSource_Enum source_,
    String type,
    String? description,
    int? pieces,
    List<String> photos,
    bool blocksOrder,
    AdminIssueStatusEnum status,
    String? assignedTo,
    DateTime createdAt,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminIssue.copyWith(...)` or call `instanceOfAdminIssue.copyWith.fieldName(value)` for a single field.
class _$AdminIssueCWProxyImpl implements _$AdminIssueCWProxy {
  const _$AdminIssueCWProxyImpl(this._value);

  final AdminIssue _value;

  @override
  AdminIssue id(String id) => call(id: id);

  @override
  AdminIssue number(int number) => call(number: number);

  @override
  AdminIssue order(AdminOrderRow order) => call(order: order);

  @override
  AdminIssue source_(AdminIssueSource_Enum source_) => call(source_: source_);

  @override
  AdminIssue type(String type) => call(type: type);

  @override
  AdminIssue description(String? description) => call(description: description);

  @override
  AdminIssue pieces(int? pieces) => call(pieces: pieces);

  @override
  AdminIssue photos(List<String> photos) => call(photos: photos);

  @override
  AdminIssue blocksOrder(bool blocksOrder) => call(blocksOrder: blocksOrder);

  @override
  AdminIssue status(AdminIssueStatusEnum status) => call(status: status);

  @override
  AdminIssue assignedTo(String? assignedTo) => call(assignedTo: assignedTo);

  @override
  AdminIssue createdAt(DateTime createdAt) => call(createdAt: createdAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminIssue(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminIssue(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminIssue call({
    Object? id = const $CopyWithPlaceholder(),
    Object? number = const $CopyWithPlaceholder(),
    Object? order = const $CopyWithPlaceholder(),
    Object? source_ = const $CopyWithPlaceholder(),
    Object? type = const $CopyWithPlaceholder(),
    Object? description = const $CopyWithPlaceholder(),
    Object? pieces = const $CopyWithPlaceholder(),
    Object? photos = const $CopyWithPlaceholder(),
    Object? blocksOrder = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? assignedTo = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
  }) {
    return AdminIssue(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      number: number == const $CopyWithPlaceholder() || number == null
          ? _value.number
          // ignore: cast_nullable_to_non_nullable
          : number as int,
      order: order == const $CopyWithPlaceholder() || order == null
          ? _value.order
          // ignore: cast_nullable_to_non_nullable
          : order as AdminOrderRow,
      source_: source_ == const $CopyWithPlaceholder() || source_ == null
          ? _value.source_
          // ignore: cast_nullable_to_non_nullable
          : source_ as AdminIssueSource_Enum,
      type: type == const $CopyWithPlaceholder() || type == null
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as String,
      description: description == const $CopyWithPlaceholder()
          ? _value.description
          // ignore: cast_nullable_to_non_nullable
          : description as String?,
      pieces: pieces == const $CopyWithPlaceholder()
          ? _value.pieces
          // ignore: cast_nullable_to_non_nullable
          : pieces as int?,
      photos: photos == const $CopyWithPlaceholder() || photos == null
          ? _value.photos
          // ignore: cast_nullable_to_non_nullable
          : photos as List<String>,
      blocksOrder:
          blocksOrder == const $CopyWithPlaceholder() || blocksOrder == null
          ? _value.blocksOrder
          // ignore: cast_nullable_to_non_nullable
          : blocksOrder as bool,
      status: status == const $CopyWithPlaceholder() || status == null
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as AdminIssueStatusEnum,
      assignedTo: assignedTo == const $CopyWithPlaceholder()
          ? _value.assignedTo
          // ignore: cast_nullable_to_non_nullable
          : assignedTo as String?,
      createdAt: createdAt == const $CopyWithPlaceholder() || createdAt == null
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
    );
  }
}

extension $AdminIssueCopyWith on AdminIssue {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminIssue.copyWith(...)` or `instanceOfAdminIssue.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminIssueCWProxy get copyWith => _$AdminIssueCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminIssue _$AdminIssueFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminIssue', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'number',
          'order',
          'source',
          'type',
          'description',
          'pieces',
          'photos',
          'blocksOrder',
          'status',
          'assignedTo',
          'createdAt',
        ],
      );
      final val = AdminIssue(
        id: $checkedConvert('id', (v) => v as String),
        number: $checkedConvert('number', (v) => (v as num).toInt()),
        order: $checkedConvert(
          'order',
          (v) => AdminOrderRow.fromJson(v as Map<String, dynamic>),
        ),
        source_: $checkedConvert(
          'source',
          (v) => $enumDecode(
            _$AdminIssueSource_EnumEnumMap,
            v,
            unknownValue: AdminIssueSource_Enum.unknownDefaultOpenApi,
          ),
        ),
        type: $checkedConvert('type', (v) => v as String),
        description: $checkedConvert('description', (v) => v as String?),
        pieces: $checkedConvert('pieces', (v) => (v as num?)?.toInt()),
        photos: $checkedConvert(
          'photos',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
        blocksOrder: $checkedConvert('blocksOrder', (v) => v as bool),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(
            _$AdminIssueStatusEnumEnumMap,
            v,
            unknownValue: AdminIssueStatusEnum.unknownDefaultOpenApi,
          ),
        ),
        assignedTo: $checkedConvert('assignedTo', (v) => v as String?),
        createdAt: $checkedConvert(
          'createdAt',
          (v) => DateTime.parse(v as String),
        ),
      );
      return val;
    }, fieldKeyMap: const {'source_': 'source'});

Map<String, dynamic> _$AdminIssueToJson(AdminIssue instance) =>
    <String, dynamic>{
      'id': instance.id,
      'number': instance.number,
      'order': instance.order.toJson(),
      'source': _$AdminIssueSource_EnumEnumMap[instance.source_]!,
      'type': instance.type,
      'description': instance.description,
      'pieces': instance.pieces,
      'photos': instance.photos,
      'blocksOrder': instance.blocksOrder,
      'status': _$AdminIssueStatusEnumEnumMap[instance.status]!,
      'assignedTo': instance.assignedTo,
      'createdAt': instance.createdAt.toIso8601String(),
    };

const _$AdminIssueSource_EnumEnumMap = {
  AdminIssueSource_Enum.customer: 'customer',
  AdminIssueSource_Enum.driver: 'driver',
  AdminIssueSource_Enum.laundry: 'laundry',
  AdminIssueSource_Enum.admin: 'admin',
  AdminIssueSource_Enum.system: 'system',
  AdminIssueSource_Enum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$AdminIssueStatusEnumEnumMap = {
  AdminIssueStatusEnum.open: 'open',
  AdminIssueStatusEnum.inProgress: 'in_progress',
  AdminIssueStatusEnum.resolved: 'resolved',
  AdminIssueStatusEnum.rejected: 'rejected',
  AdminIssueStatusEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
