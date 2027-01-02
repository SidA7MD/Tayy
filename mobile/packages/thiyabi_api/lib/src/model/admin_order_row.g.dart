// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_order_row.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminOrderRowCWProxy {
  AdminOrderRow id(String id);

  AdminOrderRow code(String code);

  AdminOrderRow customer(String customer);

  AdminOrderRow bags(int bags);

  AdminOrderRow laundry(String? laundry);

  AdminOrderRow total(int? total);

  AdminOrderRow totalIsFinal(bool totalIsFinal);

  AdminOrderRow status(AdminOrderRowStatusEnum status);

  AdminOrderRow onHold(bool onHold);

  AdminOrderRow late_(bool late_);

  AdminOrderRow lateReason(AdminOrderRowLateReasonEnum? lateReason);

  AdminOrderRow placedAt(DateTime placedAt);

  AdminOrderRow pickupFrom(DateTime pickupFrom);

  AdminOrderRow pickupTo(DateTime pickupTo);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminOrderRow(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminOrderRow(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminOrderRow call({
    String id,
    String code,
    String customer,
    int bags,
    String? laundry,
    int? total,
    bool totalIsFinal,
    AdminOrderRowStatusEnum status,
    bool onHold,
    bool late_,
    AdminOrderRowLateReasonEnum? lateReason,
    DateTime placedAt,
    DateTime pickupFrom,
    DateTime pickupTo,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminOrderRow.copyWith(...)` or call `instanceOfAdminOrderRow.copyWith.fieldName(value)` for a single field.
class _$AdminOrderRowCWProxyImpl implements _$AdminOrderRowCWProxy {
  const _$AdminOrderRowCWProxyImpl(this._value);

  final AdminOrderRow _value;

  @override
  AdminOrderRow id(String id) => call(id: id);

  @override
  AdminOrderRow code(String code) => call(code: code);

  @override
  AdminOrderRow customer(String customer) => call(customer: customer);

  @override
  AdminOrderRow bags(int bags) => call(bags: bags);

  @override
  AdminOrderRow laundry(String? laundry) => call(laundry: laundry);

  @override
  AdminOrderRow total(int? total) => call(total: total);

  @override
  AdminOrderRow totalIsFinal(bool totalIsFinal) =>
      call(totalIsFinal: totalIsFinal);

  @override
  AdminOrderRow status(AdminOrderRowStatusEnum status) => call(status: status);

  @override
  AdminOrderRow onHold(bool onHold) => call(onHold: onHold);

  @override
  AdminOrderRow late_(bool late_) => call(late_: late_);

  @override
  AdminOrderRow lateReason(AdminOrderRowLateReasonEnum? lateReason) =>
      call(lateReason: lateReason);

  @override
  AdminOrderRow placedAt(DateTime placedAt) => call(placedAt: placedAt);

  @override
  AdminOrderRow pickupFrom(DateTime pickupFrom) => call(pickupFrom: pickupFrom);

  @override
  AdminOrderRow pickupTo(DateTime pickupTo) => call(pickupTo: pickupTo);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminOrderRow(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminOrderRow(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminOrderRow call({
    Object? id = const $CopyWithPlaceholder(),
    Object? code = const $CopyWithPlaceholder(),
    Object? customer = const $CopyWithPlaceholder(),
    Object? bags = const $CopyWithPlaceholder(),
    Object? laundry = const $CopyWithPlaceholder(),
    Object? total = const $CopyWithPlaceholder(),
    Object? totalIsFinal = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? onHold = const $CopyWithPlaceholder(),
    Object? late_ = const $CopyWithPlaceholder(),
    Object? lateReason = const $CopyWithPlaceholder(),
    Object? placedAt = const $CopyWithPlaceholder(),
    Object? pickupFrom = const $CopyWithPlaceholder(),
    Object? pickupTo = const $CopyWithPlaceholder(),
  }) {
    return AdminOrderRow(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      code: code == const $CopyWithPlaceholder() || code == null
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
      customer: customer == const $CopyWithPlaceholder() || customer == null
          ? _value.customer
          // ignore: cast_nullable_to_non_nullable
          : customer as String,
      bags: bags == const $CopyWithPlaceholder() || bags == null
          ? _value.bags
          // ignore: cast_nullable_to_non_nullable
          : bags as int,
      laundry: laundry == const $CopyWithPlaceholder()
          ? _value.laundry
          // ignore: cast_nullable_to_non_nullable
          : laundry as String?,
      total: total == const $CopyWithPlaceholder()
          ? _value.total
          // ignore: cast_nullable_to_non_nullable
          : total as int?,
      totalIsFinal:
          totalIsFinal == const $CopyWithPlaceholder() || totalIsFinal == null
          ? _value.totalIsFinal
          // ignore: cast_nullable_to_non_nullable
          : totalIsFinal as bool,
      status: status == const $CopyWithPlaceholder() || status == null
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as AdminOrderRowStatusEnum,
      onHold: onHold == const $CopyWithPlaceholder() || onHold == null
          ? _value.onHold
          // ignore: cast_nullable_to_non_nullable
          : onHold as bool,
      late_: late_ == const $CopyWithPlaceholder() || late_ == null
          ? _value.late_
          // ignore: cast_nullable_to_non_nullable
          : late_ as bool,
      lateReason: lateReason == const $CopyWithPlaceholder()
          ? _value.lateReason
          // ignore: cast_nullable_to_non_nullable
          : lateReason as AdminOrderRowLateReasonEnum?,
      placedAt: placedAt == const $CopyWithPlaceholder() || placedAt == null
          ? _value.placedAt
          // ignore: cast_nullable_to_non_nullable
          : placedAt as DateTime,
      pickupFrom:
          pickupFrom == const $CopyWithPlaceholder() || pickupFrom == null
          ? _value.pickupFrom
          // ignore: cast_nullable_to_non_nullable
          : pickupFrom as DateTime,
      pickupTo: pickupTo == const $CopyWithPlaceholder() || pickupTo == null
          ? _value.pickupTo
          // ignore: cast_nullable_to_non_nullable
          : pickupTo as DateTime,
    );
  }
}

extension $AdminOrderRowCopyWith on AdminOrderRow {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminOrderRow.copyWith(...)` or `instanceOfAdminOrderRow.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminOrderRowCWProxy get copyWith => _$AdminOrderRowCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminOrderRow _$AdminOrderRowFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminOrderRow', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'code',
      'customer',
      'bags',
      'laundry',
      'total',
      'totalIsFinal',
      'status',
      'onHold',
      'late',
      'lateReason',
      'placedAt',
      'pickupFrom',
      'pickupTo',
    ],
  );
  final val = AdminOrderRow(
    id: $checkedConvert('id', (v) => v as String),
    code: $checkedConvert('code', (v) => v as String),
    customer: $checkedConvert('customer', (v) => v as String),
    bags: $checkedConvert('bags', (v) => (v as num).toInt()),
    laundry: $checkedConvert('laundry', (v) => v as String?),
    total: $checkedConvert('total', (v) => (v as num?)?.toInt()),
    totalIsFinal: $checkedConvert('totalIsFinal', (v) => v as bool),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(
        _$AdminOrderRowStatusEnumEnumMap,
        v,
        unknownValue: AdminOrderRowStatusEnum.unknownDefaultOpenApi,
      ),
    ),
    onHold: $checkedConvert('onHold', (v) => v as bool),
    late_: $checkedConvert('late', (v) => v as bool),
    lateReason: $checkedConvert(
      'lateReason',
      (v) => $enumDecodeNullable(
        _$AdminOrderRowLateReasonEnumEnumMap,
        v,
        unknownValue: AdminOrderRowLateReasonEnum.unknownDefaultOpenApi,
      ),
    ),
    placedAt: $checkedConvert('placedAt', (v) => DateTime.parse(v as String)),
    pickupFrom: $checkedConvert(
      'pickupFrom',
      (v) => DateTime.parse(v as String),
    ),
    pickupTo: $checkedConvert('pickupTo', (v) => DateTime.parse(v as String)),
  );
  return val;
}, fieldKeyMap: const {'late_': 'late'});

Map<String, dynamic> _$AdminOrderRowToJson(AdminOrderRow instance) =>
    <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'customer': instance.customer,
      'bags': instance.bags,
      'laundry': instance.laundry,
      'total': instance.total,
      'totalIsFinal': instance.totalIsFinal,
      'status': _$AdminOrderRowStatusEnumEnumMap[instance.status]!,
      'onHold': instance.onHold,
      'late': instance.late_,
      'lateReason': _$AdminOrderRowLateReasonEnumEnumMap[instance.lateReason],
      'placedAt': instance.placedAt.toIso8601String(),
      'pickupFrom': instance.pickupFrom.toIso8601String(),
      'pickupTo': instance.pickupTo.toIso8601String(),
    };

const _$AdminOrderRowStatusEnumEnumMap = {
  AdminOrderRowStatusEnum.placed: 'placed',
  AdminOrderRowStatusEnum.dispatched: 'dispatched',
  AdminOrderRowStatusEnum.pickupEnRoute: 'pickup_en_route',
  AdminOrderRowStatusEnum.pickedUp: 'picked_up',
  AdminOrderRowStatusEnum.atLaundry: 'at_laundry',
  AdminOrderRowStatusEnum.washing: 'washing',
  AdminOrderRowStatusEnum.ready: 'ready',
  AdminOrderRowStatusEnum.outForDelivery: 'out_for_delivery',
  AdminOrderRowStatusEnum.delivered: 'delivered',
  AdminOrderRowStatusEnum.cancelled: 'cancelled',
  AdminOrderRowStatusEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$AdminOrderRowLateReasonEnumEnumMap = {
  AdminOrderRowLateReasonEnum.noDriver: 'no_driver',
  AdminOrderRowLateReasonEnum.notDispatched: 'not_dispatched',
  AdminOrderRowLateReasonEnum.notCollected: 'not_collected',
  AdminOrderRowLateReasonEnum.notReceived: 'not_received',
  AdminOrderRowLateReasonEnum.notReady: 'not_ready',
  AdminOrderRowLateReasonEnum.notReturned: 'not_returned',
  AdminOrderRowLateReasonEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
