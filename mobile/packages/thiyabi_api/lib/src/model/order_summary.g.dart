// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_summary.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$OrderSummaryCWProxy {
  OrderSummary id(String id);

  OrderSummary code(String code);

  OrderSummary status(OrderSummaryStatusEnum status);

  OrderSummary bags(int bags);

  OrderSummary pieces(int? pieces);

  OrderSummary total(int? total);

  OrderSummary placedAt(DateTime placedAt);

  OrderSummary returnBy(DateTime returnBy);

  OrderSummary arrival(Arrival? arrival);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `OrderSummary(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// OrderSummary(...).copyWith(id: 12, name: "My name")
  /// ```
  OrderSummary call({
    String id,
    String code,
    OrderSummaryStatusEnum status,
    int bags,
    int? pieces,
    int? total,
    DateTime placedAt,
    DateTime returnBy,
    Arrival? arrival,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfOrderSummary.copyWith(...)` or call `instanceOfOrderSummary.copyWith.fieldName(value)` for a single field.
class _$OrderSummaryCWProxyImpl implements _$OrderSummaryCWProxy {
  const _$OrderSummaryCWProxyImpl(this._value);

  final OrderSummary _value;

  @override
  OrderSummary id(String id) => call(id: id);

  @override
  OrderSummary code(String code) => call(code: code);

  @override
  OrderSummary status(OrderSummaryStatusEnum status) => call(status: status);

  @override
  OrderSummary bags(int bags) => call(bags: bags);

  @override
  OrderSummary pieces(int? pieces) => call(pieces: pieces);

  @override
  OrderSummary total(int? total) => call(total: total);

  @override
  OrderSummary placedAt(DateTime placedAt) => call(placedAt: placedAt);

  @override
  OrderSummary returnBy(DateTime returnBy) => call(returnBy: returnBy);

  @override
  OrderSummary arrival(Arrival? arrival) => call(arrival: arrival);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `OrderSummary(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// OrderSummary(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  OrderSummary call({
    Object? id = const $CopyWithPlaceholder(),
    Object? code = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? bags = const $CopyWithPlaceholder(),
    Object? pieces = const $CopyWithPlaceholder(),
    Object? total = const $CopyWithPlaceholder(),
    Object? placedAt = const $CopyWithPlaceholder(),
    Object? returnBy = const $CopyWithPlaceholder(),
    Object? arrival = const $CopyWithPlaceholder(),
  }) {
    return OrderSummary(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      code: code == const $CopyWithPlaceholder() || code == null
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
      status: status == const $CopyWithPlaceholder() || status == null
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as OrderSummaryStatusEnum,
      bags: bags == const $CopyWithPlaceholder() || bags == null
          ? _value.bags
          // ignore: cast_nullable_to_non_nullable
          : bags as int,
      pieces: pieces == const $CopyWithPlaceholder()
          ? _value.pieces
          // ignore: cast_nullable_to_non_nullable
          : pieces as int?,
      total: total == const $CopyWithPlaceholder()
          ? _value.total
          // ignore: cast_nullable_to_non_nullable
          : total as int?,
      placedAt: placedAt == const $CopyWithPlaceholder() || placedAt == null
          ? _value.placedAt
          // ignore: cast_nullable_to_non_nullable
          : placedAt as DateTime,
      returnBy: returnBy == const $CopyWithPlaceholder() || returnBy == null
          ? _value.returnBy
          // ignore: cast_nullable_to_non_nullable
          : returnBy as DateTime,
      arrival: arrival == const $CopyWithPlaceholder()
          ? _value.arrival
          // ignore: cast_nullable_to_non_nullable
          : arrival as Arrival?,
    );
  }
}

extension $OrderSummaryCopyWith on OrderSummary {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfOrderSummary.copyWith(...)` or `instanceOfOrderSummary.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$OrderSummaryCWProxy get copyWith => _$OrderSummaryCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderSummary _$OrderSummaryFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('OrderSummary', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'code',
      'status',
      'bags',
      'pieces',
      'total',
      'placedAt',
      'returnBy',
      'arrival',
    ],
  );
  final val = OrderSummary(
    id: $checkedConvert('id', (v) => v as String),
    code: $checkedConvert('code', (v) => v as String),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(
        _$OrderSummaryStatusEnumEnumMap,
        v,
        unknownValue: OrderSummaryStatusEnum.unknownDefaultOpenApi,
      ),
    ),
    bags: $checkedConvert('bags', (v) => (v as num).toInt()),
    pieces: $checkedConvert('pieces', (v) => (v as num?)?.toInt()),
    total: $checkedConvert('total', (v) => (v as num?)?.toInt()),
    placedAt: $checkedConvert('placedAt', (v) => DateTime.parse(v as String)),
    returnBy: $checkedConvert('returnBy', (v) => DateTime.parse(v as String)),
    arrival: $checkedConvert(
      'arrival',
      (v) => v == null ? null : Arrival.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$OrderSummaryToJson(OrderSummary instance) =>
    <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'status': _$OrderSummaryStatusEnumEnumMap[instance.status]!,
      'bags': instance.bags,
      'pieces': instance.pieces,
      'total': instance.total,
      'placedAt': instance.placedAt.toIso8601String(),
      'returnBy': instance.returnBy.toIso8601String(),
      'arrival': instance.arrival?.toJson(),
    };

const _$OrderSummaryStatusEnumEnumMap = {
  OrderSummaryStatusEnum.placed: 'placed',
  OrderSummaryStatusEnum.dispatched: 'dispatched',
  OrderSummaryStatusEnum.pickupEnRoute: 'pickup_en_route',
  OrderSummaryStatusEnum.pickedUp: 'picked_up',
  OrderSummaryStatusEnum.atLaundry: 'at_laundry',
  OrderSummaryStatusEnum.washing: 'washing',
  OrderSummaryStatusEnum.ready: 'ready',
  OrderSummaryStatusEnum.outForDelivery: 'out_for_delivery',
  OrderSummaryStatusEnum.delivered: 'delivered',
  OrderSummaryStatusEnum.cancelled: 'cancelled',
  OrderSummaryStatusEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
