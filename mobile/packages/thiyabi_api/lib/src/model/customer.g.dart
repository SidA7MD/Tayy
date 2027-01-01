// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CustomerCWProxy {
  Customer id(String id);

  Customer fullName(String fullName);

  Customer phone(String phone);

  Customer zone(Zone zone);

  Customer locale(CustomerLocaleEnum locale);

  Customer pushOrders(bool pushOrders);

  Customer pushOffers(bool pushOffers);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Customer(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Customer(...).copyWith(id: 12, name: "My name")
  /// ```
  Customer call({
    String id,
    String fullName,
    String phone,
    Zone zone,
    CustomerLocaleEnum locale,
    bool pushOrders,
    bool pushOffers,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCustomer.copyWith(...)` or call `instanceOfCustomer.copyWith.fieldName(value)` for a single field.
class _$CustomerCWProxyImpl implements _$CustomerCWProxy {
  const _$CustomerCWProxyImpl(this._value);

  final Customer _value;

  @override
  Customer id(String id) => call(id: id);

  @override
  Customer fullName(String fullName) => call(fullName: fullName);

  @override
  Customer phone(String phone) => call(phone: phone);

  @override
  Customer zone(Zone zone) => call(zone: zone);

  @override
  Customer locale(CustomerLocaleEnum locale) => call(locale: locale);

  @override
  Customer pushOrders(bool pushOrders) => call(pushOrders: pushOrders);

  @override
  Customer pushOffers(bool pushOffers) => call(pushOffers: pushOffers);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Customer(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Customer(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  Customer call({
    Object? id = const $CopyWithPlaceholder(),
    Object? fullName = const $CopyWithPlaceholder(),
    Object? phone = const $CopyWithPlaceholder(),
    Object? zone = const $CopyWithPlaceholder(),
    Object? locale = const $CopyWithPlaceholder(),
    Object? pushOrders = const $CopyWithPlaceholder(),
    Object? pushOffers = const $CopyWithPlaceholder(),
  }) {
    return Customer(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      fullName: fullName == const $CopyWithPlaceholder() || fullName == null
          ? _value.fullName
          // ignore: cast_nullable_to_non_nullable
          : fullName as String,
      phone: phone == const $CopyWithPlaceholder() || phone == null
          ? _value.phone
          // ignore: cast_nullable_to_non_nullable
          : phone as String,
      zone: zone == const $CopyWithPlaceholder() || zone == null
          ? _value.zone
          // ignore: cast_nullable_to_non_nullable
          : zone as Zone,
      locale: locale == const $CopyWithPlaceholder() || locale == null
          ? _value.locale
          // ignore: cast_nullable_to_non_nullable
          : locale as CustomerLocaleEnum,
      pushOrders:
          pushOrders == const $CopyWithPlaceholder() || pushOrders == null
          ? _value.pushOrders
          // ignore: cast_nullable_to_non_nullable
          : pushOrders as bool,
      pushOffers:
          pushOffers == const $CopyWithPlaceholder() || pushOffers == null
          ? _value.pushOffers
          // ignore: cast_nullable_to_non_nullable
          : pushOffers as bool,
    );
  }
}

extension $CustomerCopyWith on Customer {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCustomer.copyWith(...)` or `instanceOfCustomer.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CustomerCWProxy get copyWith => _$CustomerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Customer _$CustomerFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Customer', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'fullName',
          'phone',
          'zone',
          'locale',
          'pushOrders',
          'pushOffers',
        ],
      );
      final val = Customer(
        id: $checkedConvert('id', (v) => v as String),
        fullName: $checkedConvert('fullName', (v) => v as String),
        phone: $checkedConvert('phone', (v) => v as String),
        zone: $checkedConvert(
          'zone',
          (v) => Zone.fromJson(v as Map<String, dynamic>),
        ),
        locale: $checkedConvert(
          'locale',
          (v) => $enumDecode(
            _$CustomerLocaleEnumEnumMap,
            v,
            unknownValue: CustomerLocaleEnum.unknownDefaultOpenApi,
          ),
        ),
        pushOrders: $checkedConvert('pushOrders', (v) => v as bool),
        pushOffers: $checkedConvert('pushOffers', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$CustomerToJson(Customer instance) => <String, dynamic>{
  'id': instance.id,
  'fullName': instance.fullName,
  'phone': instance.phone,
  'zone': instance.zone.toJson(),
  'locale': _$CustomerLocaleEnumEnumMap[instance.locale]!,
  'pushOrders': instance.pushOrders,
  'pushOffers': instance.pushOffers,
};

const _$CustomerLocaleEnumEnumMap = {
  CustomerLocaleEnum.ar: 'ar',
  CustomerLocaleEnum.fr: 'fr',
  CustomerLocaleEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
