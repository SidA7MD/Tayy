// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stop_summary.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$StopSummaryCWProxy {
  StopSummary id(String id);

  StopSummary type(StopSummaryTypeEnum type);

  StopSummary status(StopSummaryStatusEnum status);

  StopSummary position(int position);

  StopSummary title(String title);

  StopSummary zone(Name? zone);

  StopSummary from(DateTime? from);

  StopSummary to(DateTime? to);

  StopSummary orderCode(String orderCode);

  StopSummary bags(int bags);

  StopSummary expectedAt(DateTime? expectedAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `StopSummary(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// StopSummary(...).copyWith(id: 12, name: "My name")
  /// ```
  StopSummary call({
    String id,
    StopSummaryTypeEnum type,
    StopSummaryStatusEnum status,
    int position,
    String title,
    Name? zone,
    DateTime? from,
    DateTime? to,
    String orderCode,
    int bags,
    DateTime? expectedAt,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfStopSummary.copyWith(...)` or call `instanceOfStopSummary.copyWith.fieldName(value)` for a single field.
class _$StopSummaryCWProxyImpl implements _$StopSummaryCWProxy {
  const _$StopSummaryCWProxyImpl(this._value);

  final StopSummary _value;

  @override
  StopSummary id(String id) => call(id: id);

  @override
  StopSummary type(StopSummaryTypeEnum type) => call(type: type);

  @override
  StopSummary status(StopSummaryStatusEnum status) => call(status: status);

  @override
  StopSummary position(int position) => call(position: position);

  @override
  StopSummary title(String title) => call(title: title);

  @override
  StopSummary zone(Name? zone) => call(zone: zone);

  @override
  StopSummary from(DateTime? from) => call(from: from);

  @override
  StopSummary to(DateTime? to) => call(to: to);

  @override
  StopSummary orderCode(String orderCode) => call(orderCode: orderCode);

  @override
  StopSummary bags(int bags) => call(bags: bags);

  @override
  StopSummary expectedAt(DateTime? expectedAt) => call(expectedAt: expectedAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `StopSummary(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// StopSummary(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  StopSummary call({
    Object? id = const $CopyWithPlaceholder(),
    Object? type = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? position = const $CopyWithPlaceholder(),
    Object? title = const $CopyWithPlaceholder(),
    Object? zone = const $CopyWithPlaceholder(),
    Object? from = const $CopyWithPlaceholder(),
    Object? to = const $CopyWithPlaceholder(),
    Object? orderCode = const $CopyWithPlaceholder(),
    Object? bags = const $CopyWithPlaceholder(),
    Object? expectedAt = const $CopyWithPlaceholder(),
  }) {
    return StopSummary(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      type: type == const $CopyWithPlaceholder() || type == null
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as StopSummaryTypeEnum,
      status: status == const $CopyWithPlaceholder() || status == null
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as StopSummaryStatusEnum,
      position: position == const $CopyWithPlaceholder() || position == null
          ? _value.position
          // ignore: cast_nullable_to_non_nullable
          : position as int,
      title: title == const $CopyWithPlaceholder() || title == null
          ? _value.title
          // ignore: cast_nullable_to_non_nullable
          : title as String,
      zone: zone == const $CopyWithPlaceholder()
          ? _value.zone
          // ignore: cast_nullable_to_non_nullable
          : zone as Name?,
      from: from == const $CopyWithPlaceholder()
          ? _value.from
          // ignore: cast_nullable_to_non_nullable
          : from as DateTime?,
      to: to == const $CopyWithPlaceholder()
          ? _value.to
          // ignore: cast_nullable_to_non_nullable
          : to as DateTime?,
      orderCode: orderCode == const $CopyWithPlaceholder() || orderCode == null
          ? _value.orderCode
          // ignore: cast_nullable_to_non_nullable
          : orderCode as String,
      bags: bags == const $CopyWithPlaceholder() || bags == null
          ? _value.bags
          // ignore: cast_nullable_to_non_nullable
          : bags as int,
      expectedAt: expectedAt == const $CopyWithPlaceholder()
          ? _value.expectedAt
          // ignore: cast_nullable_to_non_nullable
          : expectedAt as DateTime?,
    );
  }
}

extension $StopSummaryCopyWith on StopSummary {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfStopSummary.copyWith(...)` or `instanceOfStopSummary.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$StopSummaryCWProxy get copyWith => _$StopSummaryCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StopSummary _$StopSummaryFromJson(Map<String, dynamic> json) =>
    $checkedCreate('StopSummary', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'type',
          'status',
          'position',
          'title',
          'zone',
          'from',
          'to',
          'orderCode',
          'bags',
          'expectedAt',
        ],
      );
      final val = StopSummary(
        id: $checkedConvert('id', (v) => v as String),
        type: $checkedConvert(
          'type',
          (v) => $enumDecode(
            _$StopSummaryTypeEnumEnumMap,
            v,
            unknownValue: StopSummaryTypeEnum.unknownDefaultOpenApi,
          ),
        ),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(
            _$StopSummaryStatusEnumEnumMap,
            v,
            unknownValue: StopSummaryStatusEnum.unknownDefaultOpenApi,
          ),
        ),
        position: $checkedConvert('position', (v) => (v as num).toInt()),
        title: $checkedConvert('title', (v) => v as String),
        zone: $checkedConvert(
          'zone',
          (v) => v == null ? null : Name.fromJson(v as Map<String, dynamic>),
        ),
        from: $checkedConvert(
          'from',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        to: $checkedConvert(
          'to',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        orderCode: $checkedConvert('orderCode', (v) => v as String),
        bags: $checkedConvert('bags', (v) => (v as num).toInt()),
        expectedAt: $checkedConvert(
          'expectedAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$StopSummaryToJson(StopSummary instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': _$StopSummaryTypeEnumEnumMap[instance.type]!,
      'status': _$StopSummaryStatusEnumEnumMap[instance.status]!,
      'position': instance.position,
      'title': instance.title,
      'zone': instance.zone?.toJson(),
      'from': instance.from?.toIso8601String(),
      'to': instance.to?.toIso8601String(),
      'orderCode': instance.orderCode,
      'bags': instance.bags,
      'expectedAt': instance.expectedAt?.toIso8601String(),
    };

const _$StopSummaryTypeEnumEnumMap = {
  StopSummaryTypeEnum.pickup: 'pickup',
  StopSummaryTypeEnum.laundryDropoff: 'laundry_dropoff',
  StopSummaryTypeEnum.laundryCollect: 'laundry_collect',
  StopSummaryTypeEnum.delivery: 'delivery',
  StopSummaryTypeEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$StopSummaryStatusEnumEnumMap = {
  StopSummaryStatusEnum.pending: 'pending',
  StopSummaryStatusEnum.enRoute: 'en_route',
  StopSummaryStatusEnum.arrived: 'arrived',
  StopSummaryStatusEnum.handedOver: 'handed_over',
  StopSummaryStatusEnum.done: 'done',
  StopSummaryStatusEnum.failed: 'failed',
  StopSummaryStatusEnum.cancelled: 'cancelled',
  StopSummaryStatusEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
