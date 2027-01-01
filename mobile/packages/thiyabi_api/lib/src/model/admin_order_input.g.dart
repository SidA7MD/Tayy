// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_order_input.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminOrderInputCWProxy {
  AdminOrderInput customerName(String customerName);

  AdminOrderInput customerPhone(String customerPhone);

  AdminOrderInput address(AddressInput address);

  AdminOrderInput slotId(String slotId);

  AdminOrderInput bags(int bags);

  AdminOrderInput estimate(List<ItemInput>? estimate);

  AdminOrderInput separateWhites(bool? separateWhites);

  AdminOrderInput lightStarch(bool? lightStarch);

  AdminOrderInput paymentMethod(AdminOrderInputPaymentMethodEnum paymentMethod);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminOrderInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminOrderInput(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminOrderInput call({
    String customerName,
    String customerPhone,
    AddressInput address,
    String slotId,
    int bags,
    List<ItemInput>? estimate,
    bool? separateWhites,
    bool? lightStarch,
    AdminOrderInputPaymentMethodEnum paymentMethod,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminOrderInput.copyWith(...)` or call `instanceOfAdminOrderInput.copyWith.fieldName(value)` for a single field.
class _$AdminOrderInputCWProxyImpl implements _$AdminOrderInputCWProxy {
  const _$AdminOrderInputCWProxyImpl(this._value);

  final AdminOrderInput _value;

  @override
  AdminOrderInput customerName(String customerName) =>
      call(customerName: customerName);

  @override
  AdminOrderInput customerPhone(String customerPhone) =>
      call(customerPhone: customerPhone);

  @override
  AdminOrderInput address(AddressInput address) => call(address: address);

  @override
  AdminOrderInput slotId(String slotId) => call(slotId: slotId);

  @override
  AdminOrderInput bags(int bags) => call(bags: bags);

  @override
  AdminOrderInput estimate(List<ItemInput>? estimate) =>
      call(estimate: estimate);

  @override
  AdminOrderInput separateWhites(bool? separateWhites) =>
      call(separateWhites: separateWhites);

  @override
  AdminOrderInput lightStarch(bool? lightStarch) =>
      call(lightStarch: lightStarch);

  @override
  AdminOrderInput paymentMethod(
    AdminOrderInputPaymentMethodEnum paymentMethod,
  ) => call(paymentMethod: paymentMethod);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminOrderInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminOrderInput(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminOrderInput call({
    Object? customerName = const $CopyWithPlaceholder(),
    Object? customerPhone = const $CopyWithPlaceholder(),
    Object? address = const $CopyWithPlaceholder(),
    Object? slotId = const $CopyWithPlaceholder(),
    Object? bags = const $CopyWithPlaceholder(),
    Object? estimate = const $CopyWithPlaceholder(),
    Object? separateWhites = const $CopyWithPlaceholder(),
    Object? lightStarch = const $CopyWithPlaceholder(),
    Object? paymentMethod = const $CopyWithPlaceholder(),
  }) {
    return AdminOrderInput(
      customerName:
          customerName == const $CopyWithPlaceholder() || customerName == null
          ? _value.customerName
          // ignore: cast_nullable_to_non_nullable
          : customerName as String,
      customerPhone:
          customerPhone == const $CopyWithPlaceholder() || customerPhone == null
          ? _value.customerPhone
          // ignore: cast_nullable_to_non_nullable
          : customerPhone as String,
      address: address == const $CopyWithPlaceholder() || address == null
          ? _value.address
          // ignore: cast_nullable_to_non_nullable
          : address as AddressInput,
      slotId: slotId == const $CopyWithPlaceholder() || slotId == null
          ? _value.slotId
          // ignore: cast_nullable_to_non_nullable
          : slotId as String,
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
      paymentMethod:
          paymentMethod == const $CopyWithPlaceholder() || paymentMethod == null
          ? _value.paymentMethod
          // ignore: cast_nullable_to_non_nullable
          : paymentMethod as AdminOrderInputPaymentMethodEnum,
    );
  }
}

extension $AdminOrderInputCopyWith on AdminOrderInput {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminOrderInput.copyWith(...)` or `instanceOfAdminOrderInput.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminOrderInputCWProxy get copyWith => _$AdminOrderInputCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminOrderInput _$AdminOrderInputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminOrderInput', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'customerName',
          'customerPhone',
          'address',
          'slotId',
          'bags',
          'paymentMethod',
        ],
      );
      final val = AdminOrderInput(
        customerName: $checkedConvert('customerName', (v) => v as String),
        customerPhone: $checkedConvert('customerPhone', (v) => v as String),
        address: $checkedConvert(
          'address',
          (v) => AddressInput.fromJson(v as Map<String, dynamic>),
        ),
        slotId: $checkedConvert('slotId', (v) => v as String),
        bags: $checkedConvert('bags', (v) => (v as num).toInt()),
        estimate: $checkedConvert(
          'estimate',
          (v) => (v as List<dynamic>?)
              ?.map((e) => ItemInput.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        separateWhites: $checkedConvert('separateWhites', (v) => v as bool?),
        lightStarch: $checkedConvert('lightStarch', (v) => v as bool?),
        paymentMethod: $checkedConvert(
          'paymentMethod',
          (v) => $enumDecode(
            _$AdminOrderInputPaymentMethodEnumEnumMap,
            v,
            unknownValue:
                AdminOrderInputPaymentMethodEnum.unknownDefaultOpenApi,
          ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AdminOrderInputToJson(AdminOrderInput instance) =>
    <String, dynamic>{
      'customerName': instance.customerName,
      'customerPhone': instance.customerPhone,
      'address': instance.address.toJson(),
      'slotId': instance.slotId,
      'bags': instance.bags,
      'estimate': ?instance.estimate?.map((e) => e.toJson()).toList(),
      'separateWhites': ?instance.separateWhites,
      'lightStarch': ?instance.lightStarch,
      'paymentMethod':
          _$AdminOrderInputPaymentMethodEnumEnumMap[instance.paymentMethod]!,
    };

const _$AdminOrderInputPaymentMethodEnumEnumMap = {
  AdminOrderInputPaymentMethodEnum.cash: 'cash',
  AdminOrderInputPaymentMethodEnum.bankily: 'bankily',
  AdminOrderInputPaymentMethodEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
