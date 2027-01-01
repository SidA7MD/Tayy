// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_input.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$OrderInputCWProxy {
  OrderInput slotId(String slotId);

  OrderInput addressId(String addressId);

  OrderInput bags(int bags);

  OrderInput estimate(List<ItemInput>? estimate);

  OrderInput separateWhites(bool? separateWhites);

  OrderInput lightStarch(bool? lightStarch);

  OrderInput driverNote(String? driverNote);

  OrderInput note(String? note);

  OrderInput paymentMethod(OrderInputPaymentMethodEnum paymentMethod);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `OrderInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// OrderInput(...).copyWith(id: 12, name: "My name")
  /// ```
  OrderInput call({
    String slotId,
    String addressId,
    int bags,
    List<ItemInput>? estimate,
    bool? separateWhites,
    bool? lightStarch,
    String? driverNote,
    String? note,
    OrderInputPaymentMethodEnum paymentMethod,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfOrderInput.copyWith(...)` or call `instanceOfOrderInput.copyWith.fieldName(value)` for a single field.
class _$OrderInputCWProxyImpl implements _$OrderInputCWProxy {
  const _$OrderInputCWProxyImpl(this._value);

  final OrderInput _value;

  @override
  OrderInput slotId(String slotId) => call(slotId: slotId);

  @override
  OrderInput addressId(String addressId) => call(addressId: addressId);

  @override
  OrderInput bags(int bags) => call(bags: bags);

  @override
  OrderInput estimate(List<ItemInput>? estimate) => call(estimate: estimate);

  @override
  OrderInput separateWhites(bool? separateWhites) =>
      call(separateWhites: separateWhites);

  @override
  OrderInput lightStarch(bool? lightStarch) => call(lightStarch: lightStarch);

  @override
  OrderInput driverNote(String? driverNote) => call(driverNote: driverNote);

  @override
  OrderInput note(String? note) => call(note: note);

  @override
  OrderInput paymentMethod(OrderInputPaymentMethodEnum paymentMethod) =>
      call(paymentMethod: paymentMethod);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `OrderInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// OrderInput(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  OrderInput call({
    Object? slotId = const $CopyWithPlaceholder(),
    Object? addressId = const $CopyWithPlaceholder(),
    Object? bags = const $CopyWithPlaceholder(),
    Object? estimate = const $CopyWithPlaceholder(),
    Object? separateWhites = const $CopyWithPlaceholder(),
    Object? lightStarch = const $CopyWithPlaceholder(),
    Object? driverNote = const $CopyWithPlaceholder(),
    Object? note = const $CopyWithPlaceholder(),
    Object? paymentMethod = const $CopyWithPlaceholder(),
  }) {
    return OrderInput(
      slotId: slotId == const $CopyWithPlaceholder() || slotId == null
          ? _value.slotId
          // ignore: cast_nullable_to_non_nullable
          : slotId as String,
      addressId: addressId == const $CopyWithPlaceholder() || addressId == null
          ? _value.addressId
          // ignore: cast_nullable_to_non_nullable
          : addressId as String,
      bags: bags == const $CopyWithPlaceholder() || bags == null
          ? _value.bags
          // ignore: cast_nullable_to_non_nullable
          : bags as int,
      estimate: estimate == const $CopyWithPlaceholder()
          ? _value.estimate
          // ignore: cast_nullable_to_non_nullable
          : estimate as List<ItemInput>?,
      separateWhites: separateWhites == const $CopyWithPlaceholder()
          ? _value.separateWhites
          // ignore: cast_nullable_to_non_nullable
          : separateWhites as bool?,
      lightStarch: lightStarch == const $CopyWithPlaceholder()
          ? _value.lightStarch
          // ignore: cast_nullable_to_non_nullable
          : lightStarch as bool?,
      driverNote: driverNote == const $CopyWithPlaceholder()
          ? _value.driverNote
          // ignore: cast_nullable_to_non_nullable
          : driverNote as String?,
      note: note == const $CopyWithPlaceholder()
          ? _value.note
          // ignore: cast_nullable_to_non_nullable
          : note as String?,
      paymentMethod:
          paymentMethod == const $CopyWithPlaceholder() || paymentMethod == null
          ? _value.paymentMethod
          // ignore: cast_nullable_to_non_nullable
          : paymentMethod as OrderInputPaymentMethodEnum,
    );
  }
}

extension $OrderInputCopyWith on OrderInput {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfOrderInput.copyWith(...)` or `instanceOfOrderInput.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$OrderInputCWProxy get copyWith => _$OrderInputCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderInput _$OrderInputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('OrderInput', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['slotId', 'addressId', 'bags', 'paymentMethod'],
      );
      final val = OrderInput(
        slotId: $checkedConvert('slotId', (v) => v as String),
        addressId: $checkedConvert('addressId', (v) => v as String),
        bags: $checkedConvert('bags', (v) => (v as num).toInt()),
        estimate: $checkedConvert(
          'estimate',
          (v) => (v as List<dynamic>?)
              ?.map((e) => ItemInput.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        separateWhites: $checkedConvert('separateWhites', (v) => v as bool?),
        lightStarch: $checkedConvert('lightStarch', (v) => v as bool?),
        driverNote: $checkedConvert('driverNote', (v) => v as String?),
        note: $checkedConvert('note', (v) => v as String?),
        paymentMethod: $checkedConvert(
          'paymentMethod',
          (v) => $enumDecode(
            _$OrderInputPaymentMethodEnumEnumMap,
            v,
            unknownValue: OrderInputPaymentMethodEnum.unknownDefaultOpenApi,
          ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$OrderInputToJson(OrderInput instance) =>
    <String, dynamic>{
      'slotId': instance.slotId,
      'addressId': instance.addressId,
      'bags': instance.bags,
      'estimate': ?instance.estimate?.map((e) => e.toJson()).toList(),
      'separateWhites': ?instance.separateWhites,
      'lightStarch': ?instance.lightStarch,
      'driverNote': ?instance.driverNote,
      'note': ?instance.note,
      'paymentMethod':
          _$OrderInputPaymentMethodEnumEnumMap[instance.paymentMethod]!,
    };

const _$OrderInputPaymentMethodEnumEnumMap = {
  OrderInputPaymentMethodEnum.cash: 'cash',
  OrderInputPaymentMethodEnum.bankily: 'bankily',
  OrderInputPaymentMethodEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
