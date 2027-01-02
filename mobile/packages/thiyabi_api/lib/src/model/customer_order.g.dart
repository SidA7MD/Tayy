// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_order.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CustomerOrderCWProxy {
  CustomerOrder id(String id);

  CustomerOrder code(String code);

  CustomerOrder status(CustomerOrderStatusEnum status);

  CustomerOrder onHold(bool onHold);

  CustomerOrder bags(int bags);

  CustomerOrder separateWhites(bool separateWhites);

  CustomerOrder lightStarch(bool lightStarch);

  CustomerOrder pickup(Slot pickup);

  CustomerOrder returnBy(DateTime returnBy);

  CustomerOrder address(Address address);

  CustomerOrder price(Price? price);

  CustomerOrder timeline(List<TimelineStep> timeline);

  CustomerOrder pickupCode(String? pickupCode);

  CustomerOrder paymentMethod(CustomerOrderPaymentMethodEnum paymentMethod);

  CustomerOrder paymentStatus(CustomerOrderPaymentStatusEnum paymentStatus);

  CustomerOrder actions(List<String> actions);

  CustomerOrder placedAt(DateTime placedAt);

  CustomerOrder deliveredAt(DateTime? deliveredAt);

  CustomerOrder arrival(Arrival? arrival);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerOrder(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerOrder(...).copyWith(id: 12, name: "My name")
  /// ```
  CustomerOrder call({
    String id,
    String code,
    CustomerOrderStatusEnum status,
    bool onHold,
    int bags,
    bool separateWhites,
    bool lightStarch,
    Slot pickup,
    DateTime returnBy,
    Address address,
    Price? price,
    List<TimelineStep> timeline,
    String? pickupCode,
    CustomerOrderPaymentMethodEnum paymentMethod,
    CustomerOrderPaymentStatusEnum paymentStatus,
    List<String> actions,
    DateTime placedAt,
    DateTime? deliveredAt,
    Arrival? arrival,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCustomerOrder.copyWith(...)` or call `instanceOfCustomerOrder.copyWith.fieldName(value)` for a single field.
class _$CustomerOrderCWProxyImpl implements _$CustomerOrderCWProxy {
  const _$CustomerOrderCWProxyImpl(this._value);

  final CustomerOrder _value;

  @override
  CustomerOrder id(String id) => call(id: id);

  @override
  CustomerOrder code(String code) => call(code: code);

  @override
  CustomerOrder status(CustomerOrderStatusEnum status) => call(status: status);

  @override
  CustomerOrder onHold(bool onHold) => call(onHold: onHold);

  @override
  CustomerOrder bags(int bags) => call(bags: bags);

  @override
  CustomerOrder separateWhites(bool separateWhites) =>
      call(separateWhites: separateWhites);

  @override
  CustomerOrder lightStarch(bool lightStarch) => call(lightStarch: lightStarch);

  @override
  CustomerOrder pickup(Slot pickup) => call(pickup: pickup);

  @override
  CustomerOrder returnBy(DateTime returnBy) => call(returnBy: returnBy);

  @override
  CustomerOrder address(Address address) => call(address: address);

  @override
  CustomerOrder price(Price? price) => call(price: price);

  @override
  CustomerOrder timeline(List<TimelineStep> timeline) =>
      call(timeline: timeline);

  @override
  CustomerOrder pickupCode(String? pickupCode) => call(pickupCode: pickupCode);

  @override
  CustomerOrder paymentMethod(CustomerOrderPaymentMethodEnum paymentMethod) =>
      call(paymentMethod: paymentMethod);

  @override
  CustomerOrder paymentStatus(CustomerOrderPaymentStatusEnum paymentStatus) =>
      call(paymentStatus: paymentStatus);

  @override
  CustomerOrder actions(List<String> actions) => call(actions: actions);

  @override
  CustomerOrder placedAt(DateTime placedAt) => call(placedAt: placedAt);

  @override
  CustomerOrder deliveredAt(DateTime? deliveredAt) =>
      call(deliveredAt: deliveredAt);

  @override
  CustomerOrder arrival(Arrival? arrival) => call(arrival: arrival);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerOrder(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerOrder(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CustomerOrder call({
    Object? id = const $CopyWithPlaceholder(),
    Object? code = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? onHold = const $CopyWithPlaceholder(),
    Object? bags = const $CopyWithPlaceholder(),
    Object? separateWhites = const $CopyWithPlaceholder(),
    Object? lightStarch = const $CopyWithPlaceholder(),
    Object? pickup = const $CopyWithPlaceholder(),
    Object? returnBy = const $CopyWithPlaceholder(),
    Object? address = const $CopyWithPlaceholder(),
    Object? price = const $CopyWithPlaceholder(),
    Object? timeline = const $CopyWithPlaceholder(),
    Object? pickupCode = const $CopyWithPlaceholder(),
    Object? paymentMethod = const $CopyWithPlaceholder(),
    Object? paymentStatus = const $CopyWithPlaceholder(),
    Object? actions = const $CopyWithPlaceholder(),
    Object? placedAt = const $CopyWithPlaceholder(),
    Object? deliveredAt = const $CopyWithPlaceholder(),
    Object? arrival = const $CopyWithPlaceholder(),
  }) {
    return CustomerOrder(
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
          : status as CustomerOrderStatusEnum,
      onHold: onHold == const $CopyWithPlaceholder() || onHold == null
          ? _value.onHold
          // ignore: cast_nullable_to_non_nullable
          : onHold as bool,
      bags: bags == const $CopyWithPlaceholder() || bags == null
          ? _value.bags
          // ignore: cast_nullable_to_non_nullable
          : bags as int,
      separateWhites:
          separateWhites == const $CopyWithPlaceholder() ||
              separateWhites == null
          ? _value.separateWhites
          // ignore: cast_nullable_to_non_nullable
          : separateWhites as bool,
      lightStarch:
          lightStarch == const $CopyWithPlaceholder() || lightStarch == null
          ? _value.lightStarch
          // ignore: cast_nullable_to_non_nullable
          : lightStarch as bool,
      pickup: pickup == const $CopyWithPlaceholder() || pickup == null
          ? _value.pickup
          // ignore: cast_nullable_to_non_nullable
          : pickup as Slot,
      returnBy: returnBy == const $CopyWithPlaceholder() || returnBy == null
          ? _value.returnBy
          // ignore: cast_nullable_to_non_nullable
          : returnBy as DateTime,
      address: address == const $CopyWithPlaceholder() || address == null
          ? _value.address
          // ignore: cast_nullable_to_non_nullable
          : address as Address,
      price: price == const $CopyWithPlaceholder()
          ? _value.price
          // ignore: cast_nullable_to_non_nullable
          : price as Price?,
      timeline: timeline == const $CopyWithPlaceholder() || timeline == null
          ? _value.timeline
          // ignore: cast_nullable_to_non_nullable
          : timeline as List<TimelineStep>,
      pickupCode: pickupCode == const $CopyWithPlaceholder()
          ? _value.pickupCode
          // ignore: cast_nullable_to_non_nullable
          : pickupCode as String?,
      paymentMethod:
          paymentMethod == const $CopyWithPlaceholder() || paymentMethod == null
          ? _value.paymentMethod
          // ignore: cast_nullable_to_non_nullable
          : paymentMethod as CustomerOrderPaymentMethodEnum,
      paymentStatus:
          paymentStatus == const $CopyWithPlaceholder() || paymentStatus == null
          ? _value.paymentStatus
          // ignore: cast_nullable_to_non_nullable
          : paymentStatus as CustomerOrderPaymentStatusEnum,
      actions: actions == const $CopyWithPlaceholder() || actions == null
          ? _value.actions
          // ignore: cast_nullable_to_non_nullable
          : actions as List<String>,
      placedAt: placedAt == const $CopyWithPlaceholder() || placedAt == null
          ? _value.placedAt
          // ignore: cast_nullable_to_non_nullable
          : placedAt as DateTime,
      deliveredAt: deliveredAt == const $CopyWithPlaceholder()
          ? _value.deliveredAt
          // ignore: cast_nullable_to_non_nullable
          : deliveredAt as DateTime?,
      arrival: arrival == const $CopyWithPlaceholder()
          ? _value.arrival
          // ignore: cast_nullable_to_non_nullable
          : arrival as Arrival?,
    );
  }
}

extension $CustomerOrderCopyWith on CustomerOrder {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCustomerOrder.copyWith(...)` or `instanceOfCustomerOrder.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CustomerOrderCWProxy get copyWith => _$CustomerOrderCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerOrder _$CustomerOrderFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CustomerOrder', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'code',
      'status',
      'onHold',
      'bags',
      'separateWhites',
      'lightStarch',
      'pickup',
      'returnBy',
      'address',
      'price',
      'timeline',
      'pickupCode',
      'paymentMethod',
      'paymentStatus',
      'actions',
      'placedAt',
      'deliveredAt',
      'arrival',
    ],
  );
  final val = CustomerOrder(
    id: $checkedConvert('id', (v) => v as String),
    code: $checkedConvert('code', (v) => v as String),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(
        _$CustomerOrderStatusEnumEnumMap,
        v,
        unknownValue: CustomerOrderStatusEnum.unknownDefaultOpenApi,
      ),
    ),
    onHold: $checkedConvert('onHold', (v) => v as bool),
    bags: $checkedConvert('bags', (v) => (v as num).toInt()),
    separateWhites: $checkedConvert('separateWhites', (v) => v as bool),
    lightStarch: $checkedConvert('lightStarch', (v) => v as bool),
    pickup: $checkedConvert(
      'pickup',
      (v) => Slot.fromJson(v as Map<String, dynamic>),
    ),
    returnBy: $checkedConvert('returnBy', (v) => DateTime.parse(v as String)),
    address: $checkedConvert(
      'address',
      (v) => Address.fromJson(v as Map<String, dynamic>),
    ),
    price: $checkedConvert(
      'price',
      (v) => v == null ? null : Price.fromJson(v as Map<String, dynamic>),
    ),
    timeline: $checkedConvert(
      'timeline',
      (v) => (v as List<dynamic>)
          .map((e) => TimelineStep.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    pickupCode: $checkedConvert('pickupCode', (v) => v as String?),
    paymentMethod: $checkedConvert(
      'paymentMethod',
      (v) => $enumDecode(
        _$CustomerOrderPaymentMethodEnumEnumMap,
        v,
        unknownValue: CustomerOrderPaymentMethodEnum.unknownDefaultOpenApi,
      ),
    ),
    paymentStatus: $checkedConvert(
      'paymentStatus',
      (v) => $enumDecode(
        _$CustomerOrderPaymentStatusEnumEnumMap,
        v,
        unknownValue: CustomerOrderPaymentStatusEnum.unknownDefaultOpenApi,
      ),
    ),
    actions: $checkedConvert(
      'actions',
      (v) => (v as List<dynamic>).map((e) => e as String).toList(),
    ),
    placedAt: $checkedConvert('placedAt', (v) => DateTime.parse(v as String)),
    deliveredAt: $checkedConvert(
      'deliveredAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    arrival: $checkedConvert(
      'arrival',
      (v) => v == null ? null : Arrival.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$CustomerOrderToJson(CustomerOrder instance) =>
    <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'status': _$CustomerOrderStatusEnumEnumMap[instance.status]!,
      'onHold': instance.onHold,
      'bags': instance.bags,
      'separateWhites': instance.separateWhites,
      'lightStarch': instance.lightStarch,
      'pickup': instance.pickup.toJson(),
      'returnBy': instance.returnBy.toIso8601String(),
      'address': instance.address.toJson(),
      'price': instance.price?.toJson(),
      'timeline': instance.timeline.map((e) => e.toJson()).toList(),
      'pickupCode': instance.pickupCode,
      'paymentMethod':
          _$CustomerOrderPaymentMethodEnumEnumMap[instance.paymentMethod]!,
      'paymentStatus':
          _$CustomerOrderPaymentStatusEnumEnumMap[instance.paymentStatus]!,
      'actions': instance.actions,
      'placedAt': instance.placedAt.toIso8601String(),
      'deliveredAt': instance.deliveredAt?.toIso8601String(),
      'arrival': instance.arrival?.toJson(),
    };

const _$CustomerOrderStatusEnumEnumMap = {
  CustomerOrderStatusEnum.placed: 'placed',
  CustomerOrderStatusEnum.dispatched: 'dispatched',
  CustomerOrderStatusEnum.pickupEnRoute: 'pickup_en_route',
  CustomerOrderStatusEnum.pickedUp: 'picked_up',
  CustomerOrderStatusEnum.atLaundry: 'at_laundry',
  CustomerOrderStatusEnum.washing: 'washing',
  CustomerOrderStatusEnum.ready: 'ready',
  CustomerOrderStatusEnum.outForDelivery: 'out_for_delivery',
  CustomerOrderStatusEnum.delivered: 'delivered',
  CustomerOrderStatusEnum.cancelled: 'cancelled',
  CustomerOrderStatusEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$CustomerOrderPaymentMethodEnumEnumMap = {
  CustomerOrderPaymentMethodEnum.cash: 'cash',
  CustomerOrderPaymentMethodEnum.bankily: 'bankily',
  CustomerOrderPaymentMethodEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$CustomerOrderPaymentStatusEnumEnumMap = {
  CustomerOrderPaymentStatusEnum.unpaid: 'unpaid',
  CustomerOrderPaymentStatusEnum.pending: 'pending',
  CustomerOrderPaymentStatusEnum.paid: 'paid',
  CustomerOrderPaymentStatusEnum.partRefunded: 'part_refunded',
  CustomerOrderPaymentStatusEnum.refunded: 'refunded',
  CustomerOrderPaymentStatusEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
