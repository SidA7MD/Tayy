// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_order.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminOrderCWProxy {
  AdminOrder id(String id);

  AdminOrder code(String code);

  AdminOrder status(AdminOrderStatusEnum status);

  AdminOrder onHold(bool onHold);

  AdminOrder source_(AdminOrderSource_Enum source_);

  AdminOrder customer(Contact customer);

  AdminOrder address(Address address);

  AdminOrder pickup(Slot pickup);

  AdminOrder returnBy(DateTime returnBy);

  AdminOrder laundryDueAt(DateTime laundryDueAt);

  AdminOrder bagLetters(List<String> bagLetters);

  AdminOrder driver(String? driver);

  AdminOrder laundry(LaundryLoad? laundry);

  AdminOrder price(Price? price);

  AdminOrder laundryCost(int? laundryCost);

  AdminOrder margin(int? margin);

  AdminOrder paymentStatus(String paymentStatus);

  AdminOrder payments(List<Payment> payments);

  AdminOrder issues(List<Issue> issues);

  AdminOrder pickupCode(String? pickupCode);

  AdminOrder actions(List<String> actions);

  AdminOrder version(String version);

  AdminOrder problems(List<OrderProblem> problems);

  AdminOrder lateReason(AdminOrderLateReasonEnum? lateReason);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminOrder(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminOrder(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminOrder call({
    String id,
    String code,
    AdminOrderStatusEnum status,
    bool onHold,
    AdminOrderSource_Enum source_,
    Contact customer,
    Address address,
    Slot pickup,
    DateTime returnBy,
    DateTime laundryDueAt,
    List<String> bagLetters,
    String? driver,
    LaundryLoad? laundry,
    Price? price,
    int? laundryCost,
    int? margin,
    String paymentStatus,
    List<Payment> payments,
    List<Issue> issues,
    String? pickupCode,
    List<String> actions,
    String version,
    List<OrderProblem> problems,
    AdminOrderLateReasonEnum? lateReason,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminOrder.copyWith(...)` or call `instanceOfAdminOrder.copyWith.fieldName(value)` for a single field.
class _$AdminOrderCWProxyImpl implements _$AdminOrderCWProxy {
  const _$AdminOrderCWProxyImpl(this._value);

  final AdminOrder _value;

  @override
  AdminOrder id(String id) => call(id: id);

  @override
  AdminOrder code(String code) => call(code: code);

  @override
  AdminOrder status(AdminOrderStatusEnum status) => call(status: status);

  @override
  AdminOrder onHold(bool onHold) => call(onHold: onHold);

  @override
  AdminOrder source_(AdminOrderSource_Enum source_) => call(source_: source_);

  @override
  AdminOrder customer(Contact customer) => call(customer: customer);

  @override
  AdminOrder address(Address address) => call(address: address);

  @override
  AdminOrder pickup(Slot pickup) => call(pickup: pickup);

  @override
  AdminOrder returnBy(DateTime returnBy) => call(returnBy: returnBy);

  @override
  AdminOrder laundryDueAt(DateTime laundryDueAt) =>
      call(laundryDueAt: laundryDueAt);

  @override
  AdminOrder bagLetters(List<String> bagLetters) =>
      call(bagLetters: bagLetters);

  @override
  AdminOrder driver(String? driver) => call(driver: driver);

  @override
  AdminOrder laundry(LaundryLoad? laundry) => call(laundry: laundry);

  @override
  AdminOrder price(Price? price) => call(price: price);

  @override
  AdminOrder laundryCost(int? laundryCost) => call(laundryCost: laundryCost);

  @override
  AdminOrder margin(int? margin) => call(margin: margin);

  @override
  AdminOrder paymentStatus(String paymentStatus) =>
      call(paymentStatus: paymentStatus);

  @override
  AdminOrder payments(List<Payment> payments) => call(payments: payments);

  @override
  AdminOrder issues(List<Issue> issues) => call(issues: issues);

  @override
  AdminOrder pickupCode(String? pickupCode) => call(pickupCode: pickupCode);

  @override
  AdminOrder actions(List<String> actions) => call(actions: actions);

  @override
  AdminOrder version(String version) => call(version: version);

  @override
  AdminOrder problems(List<OrderProblem> problems) => call(problems: problems);

  @override
  AdminOrder lateReason(AdminOrderLateReasonEnum? lateReason) =>
      call(lateReason: lateReason);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminOrder(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminOrder(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminOrder call({
    Object? id = const $CopyWithPlaceholder(),
    Object? code = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? onHold = const $CopyWithPlaceholder(),
    Object? source_ = const $CopyWithPlaceholder(),
    Object? customer = const $CopyWithPlaceholder(),
    Object? address = const $CopyWithPlaceholder(),
    Object? pickup = const $CopyWithPlaceholder(),
    Object? returnBy = const $CopyWithPlaceholder(),
    Object? laundryDueAt = const $CopyWithPlaceholder(),
    Object? bagLetters = const $CopyWithPlaceholder(),
    Object? driver = const $CopyWithPlaceholder(),
    Object? laundry = const $CopyWithPlaceholder(),
    Object? price = const $CopyWithPlaceholder(),
    Object? laundryCost = const $CopyWithPlaceholder(),
    Object? margin = const $CopyWithPlaceholder(),
    Object? paymentStatus = const $CopyWithPlaceholder(),
    Object? payments = const $CopyWithPlaceholder(),
    Object? issues = const $CopyWithPlaceholder(),
    Object? pickupCode = const $CopyWithPlaceholder(),
    Object? actions = const $CopyWithPlaceholder(),
    Object? version = const $CopyWithPlaceholder(),
    Object? problems = const $CopyWithPlaceholder(),
    Object? lateReason = const $CopyWithPlaceholder(),
  }) {
    return AdminOrder(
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
          : status as AdminOrderStatusEnum,
      onHold: onHold == const $CopyWithPlaceholder() || onHold == null
          ? _value.onHold
          // ignore: cast_nullable_to_non_nullable
          : onHold as bool,
      source_: source_ == const $CopyWithPlaceholder() || source_ == null
          ? _value.source_
          // ignore: cast_nullable_to_non_nullable
          : source_ as AdminOrderSource_Enum,
      customer: customer == const $CopyWithPlaceholder() || customer == null
          ? _value.customer
          // ignore: cast_nullable_to_non_nullable
          : customer as Contact,
      address: address == const $CopyWithPlaceholder() || address == null
          ? _value.address
          // ignore: cast_nullable_to_non_nullable
          : address as Address,
      pickup: pickup == const $CopyWithPlaceholder() || pickup == null
          ? _value.pickup
          // ignore: cast_nullable_to_non_nullable
          : pickup as Slot,
      returnBy: returnBy == const $CopyWithPlaceholder() || returnBy == null
          ? _value.returnBy
          // ignore: cast_nullable_to_non_nullable
          : returnBy as DateTime,
      laundryDueAt:
          laundryDueAt == const $CopyWithPlaceholder() || laundryDueAt == null
          ? _value.laundryDueAt
          // ignore: cast_nullable_to_non_nullable
          : laundryDueAt as DateTime,
      bagLetters:
          bagLetters == const $CopyWithPlaceholder() || bagLetters == null
          ? _value.bagLetters
          // ignore: cast_nullable_to_non_nullable
          : bagLetters as List<String>,
      driver: driver == const $CopyWithPlaceholder()
          ? _value.driver
          // ignore: cast_nullable_to_non_nullable
          : driver as String?,
      laundry: laundry == const $CopyWithPlaceholder()
          ? _value.laundry
          // ignore: cast_nullable_to_non_nullable
          : laundry as LaundryLoad?,
      price: price == const $CopyWithPlaceholder()
          ? _value.price
          // ignore: cast_nullable_to_non_nullable
          : price as Price?,
      laundryCost: laundryCost == const $CopyWithPlaceholder()
          ? _value.laundryCost
          // ignore: cast_nullable_to_non_nullable
          : laundryCost as int?,
      margin: margin == const $CopyWithPlaceholder()
          ? _value.margin
          // ignore: cast_nullable_to_non_nullable
          : margin as int?,
      paymentStatus:
          paymentStatus == const $CopyWithPlaceholder() || paymentStatus == null
          ? _value.paymentStatus
          // ignore: cast_nullable_to_non_nullable
          : paymentStatus as String,
      payments: payments == const $CopyWithPlaceholder() || payments == null
          ? _value.payments
          // ignore: cast_nullable_to_non_nullable
          : payments as List<Payment>,
      issues: issues == const $CopyWithPlaceholder() || issues == null
          ? _value.issues
          // ignore: cast_nullable_to_non_nullable
          : issues as List<Issue>,
      pickupCode: pickupCode == const $CopyWithPlaceholder()
          ? _value.pickupCode
          // ignore: cast_nullable_to_non_nullable
          : pickupCode as String?,
      actions: actions == const $CopyWithPlaceholder() || actions == null
          ? _value.actions
          // ignore: cast_nullable_to_non_nullable
          : actions as List<String>,
      version: version == const $CopyWithPlaceholder() || version == null
          ? _value.version
          // ignore: cast_nullable_to_non_nullable
          : version as String,
      problems: problems == const $CopyWithPlaceholder() || problems == null
          ? _value.problems
          // ignore: cast_nullable_to_non_nullable
          : problems as List<OrderProblem>,
      lateReason: lateReason == const $CopyWithPlaceholder()
          ? _value.lateReason
          // ignore: cast_nullable_to_non_nullable
          : lateReason as AdminOrderLateReasonEnum?,
    );
  }
}

extension $AdminOrderCopyWith on AdminOrder {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminOrder.copyWith(...)` or `instanceOfAdminOrder.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminOrderCWProxy get copyWith => _$AdminOrderCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminOrder _$AdminOrderFromJson(Map<String, dynamic> json) => $checkedCreate(
  'AdminOrder',
  json,
  ($checkedConvert) {
    $checkKeys(
      json,
      requiredKeys: const [
        'id',
        'code',
        'status',
        'onHold',
        'source',
        'customer',
        'address',
        'pickup',
        'returnBy',
        'laundryDueAt',
        'bagLetters',
        'driver',
        'laundry',
        'price',
        'laundryCost',
        'margin',
        'paymentStatus',
        'payments',
        'issues',
        'pickupCode',
        'actions',
        'version',
        'problems',
        'lateReason',
      ],
    );
    final val = AdminOrder(
      id: $checkedConvert('id', (v) => v as String),
      code: $checkedConvert('code', (v) => v as String),
      status: $checkedConvert(
        'status',
        (v) => $enumDecode(
          _$AdminOrderStatusEnumEnumMap,
          v,
          unknownValue: AdminOrderStatusEnum.unknownDefaultOpenApi,
        ),
      ),
      onHold: $checkedConvert('onHold', (v) => v as bool),
      source_: $checkedConvert(
        'source',
        (v) => $enumDecode(
          _$AdminOrderSource_EnumEnumMap,
          v,
          unknownValue: AdminOrderSource_Enum.unknownDefaultOpenApi,
        ),
      ),
      customer: $checkedConvert(
        'customer',
        (v) => Contact.fromJson(v as Map<String, dynamic>),
      ),
      address: $checkedConvert(
        'address',
        (v) => Address.fromJson(v as Map<String, dynamic>),
      ),
      pickup: $checkedConvert(
        'pickup',
        (v) => Slot.fromJson(v as Map<String, dynamic>),
      ),
      returnBy: $checkedConvert('returnBy', (v) => DateTime.parse(v as String)),
      laundryDueAt: $checkedConvert(
        'laundryDueAt',
        (v) => DateTime.parse(v as String),
      ),
      bagLetters: $checkedConvert(
        'bagLetters',
        (v) => (v as List<dynamic>).map((e) => e as String).toList(),
      ),
      driver: $checkedConvert('driver', (v) => v as String?),
      laundry: $checkedConvert(
        'laundry',
        (v) =>
            v == null ? null : LaundryLoad.fromJson(v as Map<String, dynamic>),
      ),
      price: $checkedConvert(
        'price',
        (v) => v == null ? null : Price.fromJson(v as Map<String, dynamic>),
      ),
      laundryCost: $checkedConvert('laundryCost', (v) => (v as num?)?.toInt()),
      margin: $checkedConvert('margin', (v) => (v as num?)?.toInt()),
      paymentStatus: $checkedConvert('paymentStatus', (v) => v as String),
      payments: $checkedConvert(
        'payments',
        (v) => (v as List<dynamic>)
            .map((e) => Payment.fromJson(e as Map<String, dynamic>))
            .toList(),
      ),
      issues: $checkedConvert(
        'issues',
        (v) => (v as List<dynamic>)
            .map((e) => Issue.fromJson(e as Map<String, dynamic>))
            .toList(),
      ),
      pickupCode: $checkedConvert('pickupCode', (v) => v as String?),
      actions: $checkedConvert(
        'actions',
        (v) => (v as List<dynamic>).map((e) => e as String).toList(),
      ),
      version: $checkedConvert('version', (v) => v as String),
      problems: $checkedConvert(
        'problems',
        (v) => (v as List<dynamic>)
            .map((e) => OrderProblem.fromJson(e as Map<String, dynamic>))
            .toList(),
      ),
      lateReason: $checkedConvert(
        'lateReason',
        (v) => $enumDecodeNullable(
          _$AdminOrderLateReasonEnumEnumMap,
          v,
          unknownValue: AdminOrderLateReasonEnum.unknownDefaultOpenApi,
        ),
      ),
    );
    return val;
  },
  fieldKeyMap: const {'source_': 'source'},
);

Map<String, dynamic> _$AdminOrderToJson(AdminOrder instance) =>
    <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'status': _$AdminOrderStatusEnumEnumMap[instance.status]!,
      'onHold': instance.onHold,
      'source': _$AdminOrderSource_EnumEnumMap[instance.source_]!,
      'customer': instance.customer.toJson(),
      'address': instance.address.toJson(),
      'pickup': instance.pickup.toJson(),
      'returnBy': instance.returnBy.toIso8601String(),
      'laundryDueAt': instance.laundryDueAt.toIso8601String(),
      'bagLetters': instance.bagLetters,
      'driver': instance.driver,
      'laundry': instance.laundry?.toJson(),
      'price': instance.price?.toJson(),
      'laundryCost': instance.laundryCost,
      'margin': instance.margin,
      'paymentStatus': instance.paymentStatus,
      'payments': instance.payments.map((e) => e.toJson()).toList(),
      'issues': instance.issues.map((e) => e.toJson()).toList(),
      'pickupCode': instance.pickupCode,
      'actions': instance.actions,
      'version': instance.version,
      'problems': instance.problems.map((e) => e.toJson()).toList(),
      'lateReason': _$AdminOrderLateReasonEnumEnumMap[instance.lateReason],
    };

const _$AdminOrderStatusEnumEnumMap = {
  AdminOrderStatusEnum.placed: 'placed',
  AdminOrderStatusEnum.dispatched: 'dispatched',
  AdminOrderStatusEnum.pickupEnRoute: 'pickup_en_route',
  AdminOrderStatusEnum.pickedUp: 'picked_up',
  AdminOrderStatusEnum.atLaundry: 'at_laundry',
  AdminOrderStatusEnum.washing: 'washing',
  AdminOrderStatusEnum.ready: 'ready',
  AdminOrderStatusEnum.outForDelivery: 'out_for_delivery',
  AdminOrderStatusEnum.delivered: 'delivered',
  AdminOrderStatusEnum.cancelled: 'cancelled',
  AdminOrderStatusEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$AdminOrderSource_EnumEnumMap = {
  AdminOrderSource_Enum.app: 'app',
  AdminOrderSource_Enum.phone: 'phone',
  AdminOrderSource_Enum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$AdminOrderLateReasonEnumEnumMap = {
  AdminOrderLateReasonEnum.noDriver: 'no_driver',
  AdminOrderLateReasonEnum.notDispatched: 'not_dispatched',
  AdminOrderLateReasonEnum.notCollected: 'not_collected',
  AdminOrderLateReasonEnum.notReceived: 'not_received',
  AdminOrderLateReasonEnum.notReady: 'not_ready',
  AdminOrderLateReasonEnum.notReturned: 'not_returned',
  AdminOrderLateReasonEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
