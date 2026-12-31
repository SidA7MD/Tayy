// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_update.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CustomerUpdateCWProxy {
  CustomerUpdate fullName(String? fullName);

  CustomerUpdate zoneId(String? zoneId);

  CustomerUpdate locale(CustomerUpdateLocaleEnum? locale);

  CustomerUpdate pushOrders(bool? pushOrders);

  CustomerUpdate pushOffers(bool? pushOffers);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerUpdate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerUpdate(...).copyWith(id: 12, name: "My name")
  /// ```
  CustomerUpdate call({
    String? fullName,
    String? zoneId,
    CustomerUpdateLocaleEnum? locale,
    bool? pushOrders,
    bool? pushOffers,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCustomerUpdate.copyWith(...)` or call `instanceOfCustomerUpdate.copyWith.fieldName(value)` for a single field.
class _$CustomerUpdateCWProxyImpl implements _$CustomerUpdateCWProxy {
  const _$CustomerUpdateCWProxyImpl(this._value);

  final CustomerUpdate _value;

  @override
  CustomerUpdate fullName(String? fullName) => call(fullName: fullName);

  @override
  CustomerUpdate zoneId(String? zoneId) => call(zoneId: zoneId);

  @override
  CustomerUpdate locale(CustomerUpdateLocaleEnum? locale) =>
      call(locale: locale);

  @override
  CustomerUpdate pushOrders(bool? pushOrders) => call(pushOrders: pushOrders);

  @override
  CustomerUpdate pushOffers(bool? pushOffers) => call(pushOffers: pushOffers);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerUpdate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerUpdate(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CustomerUpdate call({
    Object? fullName = const $CopyWithPlaceholder(),
    Object? zoneId = const $CopyWithPlaceholder(),
    Object? locale = const $CopyWithPlaceholder(),
    Object? pushOrders = const $CopyWithPlaceholder(),
    Object? pushOffers = const $CopyWithPlaceholder(),
  }) {
    return CustomerUpdate(
      fullName: fullName == const $CopyWithPlaceholder()
          ? _value.fullName
          // ignore: cast_nullable_to_non_nullable
          : fullName as String?,
      zoneId: zoneId == const $CopyWithPlaceholder()
          ? _value.zoneId
          // ignore: cast_nullable_to_non_nullable
          : zoneId as String?,
      locale: locale == const $CopyWithPlaceholder()
          ? _value.locale
          // ignore: cast_nullable_to_non_nullable
          : locale as CustomerUpdateLocaleEnum?,
      pushOrders: pushOrders == const $CopyWithPlaceholder()
          ? _value.pushOrders
          // ignore: cast_nullable_to_non_nullable
          : pushOrders as bool?,
      pushOffers: pushOffers == const $CopyWithPlaceholder()
          ? _value.pushOffers
          // ignore: cast_nullable_to_non_nullable
          : pushOffers as bool?,
    );
  }
}

extension $CustomerUpdateCopyWith on CustomerUpdate {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCustomerUpdate.copyWith(...)` or `instanceOfCustomerUpdate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CustomerUpdateCWProxy get copyWith => _$CustomerUpdateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerUpdate _$CustomerUpdateFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CustomerUpdate', json, ($checkedConvert) {
      final val = CustomerUpdate(
        fullName: $checkedConvert('fullName', (v) => v as String?),
        zoneId: $checkedConvert('zoneId', (v) => v as String?),
        locale: $checkedConvert(
          'locale',
          (v) => $enumDecodeNullable(
            _$CustomerUpdateLocaleEnumEnumMap,
            v,
            unknownValue: CustomerUpdateLocaleEnum.unknownDefaultOpenApi,
          ),
        ),
        pushOrders: $checkedConvert('pushOrders', (v) => v as bool?),
        pushOffers: $checkedConvert('pushOffers', (v) => v as bool?),
      );
      return val;
    });

Map<String, dynamic> _$CustomerUpdateToJson(CustomerUpdate instance) =>
    <String, dynamic>{
      'fullName': ?instance.fullName,
      'zoneId': ?instance.zoneId,
      'locale': ?_$CustomerUpdateLocaleEnumEnumMap[instance.locale],
      'pushOrders': ?instance.pushOrders,
      'pushOffers': ?instance.pushOffers,
    };

const _$CustomerUpdateLocaleEnumEnumMap = {
  CustomerUpdateLocaleEnum.ar: 'ar',
  CustomerUpdateLocaleEnum.fr: 'fr',
  CustomerUpdateLocaleEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
