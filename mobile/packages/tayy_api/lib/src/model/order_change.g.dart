// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_change.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$OrderChangeCWProxy {
  OrderChange slotId(String? slotId);

  OrderChange addressId(String? addressId);

  OrderChange driverNote(String? driverNote);

  OrderChange paymentMethod(OrderChangePaymentMethodEnum? paymentMethod);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `OrderChange(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// OrderChange(...).copyWith(id: 12, name: "My name")
  /// ```
  OrderChange call({
    String? slotId,
    String? addressId,
    String? driverNote,
    OrderChangePaymentMethodEnum? paymentMethod,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfOrderChange.copyWith(...)` or call `instanceOfOrderChange.copyWith.fieldName(value)` for a single field.
class _$OrderChangeCWProxyImpl implements _$OrderChangeCWProxy {
  const _$OrderChangeCWProxyImpl(this._value);

  final OrderChange _value;

  @override
  OrderChange slotId(String? slotId) => call(slotId: slotId);

  @override
  OrderChange addressId(String? addressId) => call(addressId: addressId);

  @override
  OrderChange driverNote(String? driverNote) => call(driverNote: driverNote);

  @override
  OrderChange paymentMethod(OrderChangePaymentMethodEnum? paymentMethod) =>
      call(paymentMethod: paymentMethod);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `OrderChange(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// OrderChange(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  OrderChange call({
    Object? slotId = const $CopyWithPlaceholder(),
    Object? addressId = const $CopyWithPlaceholder(),
    Object? driverNote = const $CopyWithPlaceholder(),
    Object? paymentMethod = const $CopyWithPlaceholder(),
  }) {
    return OrderChange(
      slotId: slotId == const $CopyWithPlaceholder()
          ? _value.slotId
          // ignore: cast_nullable_to_non_nullable
          : slotId as String?,
      addressId: addressId == const $CopyWithPlaceholder()
          ? _value.addressId
          // ignore: cast_nullable_to_non_nullable
          : addressId as String?,
      driverNote: driverNote == const $CopyWithPlaceholder()
          ? _value.driverNote
          // ignore: cast_nullable_to_non_nullable
          : driverNote as String?,
      paymentMethod: paymentMethod == const $CopyWithPlaceholder()
          ? _value.paymentMethod
          // ignore: cast_nullable_to_non_nullable
          : paymentMethod as OrderChangePaymentMethodEnum?,
    );
  }
}

extension $OrderChangeCopyWith on OrderChange {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfOrderChange.copyWith(...)` or `instanceOfOrderChange.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$OrderChangeCWProxy get copyWith => _$OrderChangeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderChange _$OrderChangeFromJson(Map<String, dynamic> json) =>
    $checkedCreate('OrderChange', json, ($checkedConvert) {
      final val = OrderChange(
        slotId: $checkedConvert('slotId', (v) => v as String?),
        addressId: $checkedConvert('addressId', (v) => v as String?),
        driverNote: $checkedConvert('driverNote', (v) => v as String?),
        paymentMethod: $checkedConvert(
          'paymentMethod',
          (v) => $enumDecodeNullable(
            _$OrderChangePaymentMethodEnumEnumMap,
            v,
            unknownValue: OrderChangePaymentMethodEnum.unknownDefaultOpenApi,
          ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$OrderChangeToJson(OrderChange instance) =>
    <String, dynamic>{
      'slotId': ?instance.slotId,
      'addressId': ?instance.addressId,
      'driverNote': ?instance.driverNote,
      'paymentMethod':
          ?_$OrderChangePaymentMethodEnumEnumMap[instance.paymentMethod],
    };

const _$OrderChangePaymentMethodEnumEnumMap = {
  OrderChangePaymentMethodEnum.cash: 'cash',
  OrderChangePaymentMethodEnum.bankily: 'bankily',
  OrderChangePaymentMethodEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
