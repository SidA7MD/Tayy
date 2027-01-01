// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stop.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$StopCWProxy {
  Stop id(String id);

  Stop type(StopTypeEnum type);

  Stop status(StopStatusEnum status);

  Stop orderId(String orderId);

  Stop orderCode(String orderCode);

  Stop contact(Contact contact);

  Stop line(String line);

  Stop note(String? note);

  Stop location(Point location);

  Stop from(DateTime? from);

  Stop to(DateTime? to);

  Stop bagLetters(List<String> bagLetters);

  Stop expectedBags(int expectedBags);

  Stop pieces(int? pieces);

  Stop codeRequired(bool codeRequired);

  Stop laundryDueAt(DateTime? laundryDueAt);

  Stop amountDue(int? amountDue);

  Stop paymentMethod(StopPaymentMethodEnum? paymentMethod);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Stop(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Stop(...).copyWith(id: 12, name: "My name")
  /// ```
  Stop call({
    String id,
    StopTypeEnum type,
    StopStatusEnum status,
    String orderId,
    String orderCode,
    Contact contact,
    String line,
    String? note,
    Point location,
    DateTime? from,
    DateTime? to,
    List<String> bagLetters,
    int expectedBags,
    int? pieces,
    bool codeRequired,
    DateTime? laundryDueAt,
    int? amountDue,
    StopPaymentMethodEnum? paymentMethod,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfStop.copyWith(...)` or call `instanceOfStop.copyWith.fieldName(value)` for a single field.
class _$StopCWProxyImpl implements _$StopCWProxy {
  const _$StopCWProxyImpl(this._value);

  final Stop _value;

  @override
  Stop id(String id) => call(id: id);

  @override
  Stop type(StopTypeEnum type) => call(type: type);

  @override
  Stop status(StopStatusEnum status) => call(status: status);

  @override
  Stop orderId(String orderId) => call(orderId: orderId);

  @override
  Stop orderCode(String orderCode) => call(orderCode: orderCode);

  @override
  Stop contact(Contact contact) => call(contact: contact);

  @override
  Stop line(String line) => call(line: line);

  @override
  Stop note(String? note) => call(note: note);

  @override
  Stop location(Point location) => call(location: location);

  @override
  Stop from(DateTime? from) => call(from: from);

  @override
  Stop to(DateTime? to) => call(to: to);

  @override
  Stop bagLetters(List<String> bagLetters) => call(bagLetters: bagLetters);

  @override
  Stop expectedBags(int expectedBags) => call(expectedBags: expectedBags);

  @override
  Stop pieces(int? pieces) => call(pieces: pieces);

  @override
  Stop codeRequired(bool codeRequired) => call(codeRequired: codeRequired);

  @override
  Stop laundryDueAt(DateTime? laundryDueAt) => call(laundryDueAt: laundryDueAt);

  @override
  Stop amountDue(int? amountDue) => call(amountDue: amountDue);

  @override
  Stop paymentMethod(StopPaymentMethodEnum? paymentMethod) =>
      call(paymentMethod: paymentMethod);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Stop(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Stop(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  Stop call({
    Object? id = const $CopyWithPlaceholder(),
    Object? type = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? orderId = const $CopyWithPlaceholder(),
    Object? orderCode = const $CopyWithPlaceholder(),
    Object? contact = const $CopyWithPlaceholder(),
    Object? line = const $CopyWithPlaceholder(),
    Object? note = const $CopyWithPlaceholder(),
    Object? location = const $CopyWithPlaceholder(),
    Object? from = const $CopyWithPlaceholder(),
    Object? to = const $CopyWithPlaceholder(),
    Object? bagLetters = const $CopyWithPlaceholder(),
    Object? expectedBags = const $CopyWithPlaceholder(),
    Object? pieces = const $CopyWithPlaceholder(),
    Object? codeRequired = const $CopyWithPlaceholder(),
    Object? laundryDueAt = const $CopyWithPlaceholder(),
    Object? amountDue = const $CopyWithPlaceholder(),
    Object? paymentMethod = const $CopyWithPlaceholder(),
  }) {
    return Stop(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      type: type == const $CopyWithPlaceholder() || type == null
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as StopTypeEnum,
      status: status == const $CopyWithPlaceholder() || status == null
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as StopStatusEnum,
      orderId: orderId == const $CopyWithPlaceholder() || orderId == null
          ? _value.orderId
          // ignore: cast_nullable_to_non_nullable
          : orderId as String,
      orderCode: orderCode == const $CopyWithPlaceholder() || orderCode == null
          ? _value.orderCode
          // ignore: cast_nullable_to_non_nullable
          : orderCode as String,
      contact: contact == const $CopyWithPlaceholder() || contact == null
          ? _value.contact
          // ignore: cast_nullable_to_non_nullable
          : contact as Contact,
      line: line == const $CopyWithPlaceholder() || line == null
          ? _value.line
          // ignore: cast_nullable_to_non_nullable
          : line as String,
      note: note == const $CopyWithPlaceholder()
          ? _value.note
          // ignore: cast_nullable_to_non_nullable
          : note as String?,
      location: location == const $CopyWithPlaceholder() || location == null
          ? _value.location
          // ignore: cast_nullable_to_non_nullable
          : location as Point,
      from: from == const $CopyWithPlaceholder()
          ? _value.from
          // ignore: cast_nullable_to_non_nullable
          : from as DateTime?,
      to: to == const $CopyWithPlaceholder()
          ? _value.to
          // ignore: cast_nullable_to_non_nullable
          : to as DateTime?,
      bagLetters:
          bagLetters == const $CopyWithPlaceholder() || bagLetters == null
          ? _value.bagLetters
          // ignore: cast_nullable_to_non_nullable
          : bagLetters as List<String>,
      expectedBags:
          expectedBags == const $CopyWithPlaceholder() || expectedBags == null
          ? _value.expectedBags
          // ignore: cast_nullable_to_non_nullable
          : expectedBags as int,
      pieces: pieces == const $CopyWithPlaceholder()
          ? _value.pieces
          // ignore: cast_nullable_to_non_nullable
          : pieces as int?,
      codeRequired:
          codeRequired == const $CopyWithPlaceholder() || codeRequired == null
          ? _value.codeRequired
          // ignore: cast_nullable_to_non_nullable
          : codeRequired as bool,
      laundryDueAt: laundryDueAt == const $CopyWithPlaceholder()
          ? _value.laundryDueAt
          // ignore: cast_nullable_to_non_nullable
          : laundryDueAt as DateTime?,
      amountDue: amountDue == const $CopyWithPlaceholder()
          ? _value.amountDue
          // ignore: cast_nullable_to_non_nullable
          : amountDue as int?,
      paymentMethod: paymentMethod == const $CopyWithPlaceholder()
          ? _value.paymentMethod
          // ignore: cast_nullable_to_non_nullable
          : paymentMethod as StopPaymentMethodEnum?,
    );
  }
}

extension $StopCopyWith on Stop {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfStop.copyWith(...)` or `instanceOfStop.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$StopCWProxy get copyWith => _$StopCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Stop _$StopFromJson(Map<String, dynamic> json) => $checkedCreate('Stop', json, (
  $checkedConvert,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'type',
      'status',
      'orderId',
      'orderCode',
      'contact',
      'line',
      'note',
      'location',
      'from',
      'to',
      'bagLetters',
      'expectedBags',
      'pieces',
      'codeRequired',
      'laundryDueAt',
      'amountDue',
      'paymentMethod',
    ],
  );
  final val = Stop(
    id: $checkedConvert('id', (v) => v as String),
    type: $checkedConvert(
      'type',
      (v) => $enumDecode(
        _$StopTypeEnumEnumMap,
        v,
        unknownValue: StopTypeEnum.unknownDefaultOpenApi,
      ),
    ),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(
        _$StopStatusEnumEnumMap,
        v,
        unknownValue: StopStatusEnum.unknownDefaultOpenApi,
      ),
    ),
    orderId: $checkedConvert('orderId', (v) => v as String),
    orderCode: $checkedConvert('orderCode', (v) => v as String),
    contact: $checkedConvert(
      'contact',
      (v) => Contact.fromJson(v as Map<String, dynamic>),
    ),
    line: $checkedConvert('line', (v) => v as String),
    note: $checkedConvert('note', (v) => v as String?),
    location: $checkedConvert(
      'location',
      (v) => Point.fromJson(v as Map<String, dynamic>),
    ),
    from: $checkedConvert(
      'from',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    to: $checkedConvert(
      'to',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    bagLetters: $checkedConvert(
      'bagLetters',
      (v) => (v as List<dynamic>).map((e) => e as String).toList(),
    ),
    expectedBags: $checkedConvert('expectedBags', (v) => (v as num).toInt()),
    pieces: $checkedConvert('pieces', (v) => (v as num?)?.toInt()),
    codeRequired: $checkedConvert('codeRequired', (v) => v as bool),
    laundryDueAt: $checkedConvert(
      'laundryDueAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    amountDue: $checkedConvert('amountDue', (v) => (v as num?)?.toInt()),
    paymentMethod: $checkedConvert(
      'paymentMethod',
      (v) => $enumDecodeNullable(
        _$StopPaymentMethodEnumEnumMap,
        v,
        unknownValue: StopPaymentMethodEnum.unknownDefaultOpenApi,
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$StopToJson(Stop instance) => <String, dynamic>{
  'id': instance.id,
  'type': _$StopTypeEnumEnumMap[instance.type]!,
  'status': _$StopStatusEnumEnumMap[instance.status]!,
  'orderId': instance.orderId,
  'orderCode': instance.orderCode,
  'contact': instance.contact.toJson(),
  'line': instance.line,
  'note': instance.note,
  'location': instance.location.toJson(),
  'from': instance.from?.toIso8601String(),
  'to': instance.to?.toIso8601String(),
  'bagLetters': instance.bagLetters,
  'expectedBags': instance.expectedBags,
  'pieces': instance.pieces,
  'codeRequired': instance.codeRequired,
  'laundryDueAt': instance.laundryDueAt?.toIso8601String(),
  'amountDue': instance.amountDue,
  'paymentMethod': _$StopPaymentMethodEnumEnumMap[instance.paymentMethod],
};

const _$StopTypeEnumEnumMap = {
  StopTypeEnum.pickup: 'pickup',
  StopTypeEnum.laundryDropoff: 'laundry_dropoff',
  StopTypeEnum.laundryCollect: 'laundry_collect',
  StopTypeEnum.delivery: 'delivery',
  StopTypeEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$StopStatusEnumEnumMap = {
  StopStatusEnum.pending: 'pending',
  StopStatusEnum.enRoute: 'en_route',
  StopStatusEnum.arrived: 'arrived',
  StopStatusEnum.handedOver: 'handed_over',
  StopStatusEnum.done: 'done',
  StopStatusEnum.failed: 'failed',
  StopStatusEnum.cancelled: 'cancelled',
  StopStatusEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$StopPaymentMethodEnumEnumMap = {
  StopPaymentMethodEnum.cash: 'cash',
  StopPaymentMethodEnum.bankily: 'bankily',
  StopPaymentMethodEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
