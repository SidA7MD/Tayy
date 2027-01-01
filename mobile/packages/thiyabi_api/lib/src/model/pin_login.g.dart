// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pin_login.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PinLoginCWProxy {
  PinLogin app(PinLoginAppEnum app);

  PinLogin phone(String phone);

  PinLogin pin(String pin);

  PinLogin device(Device device);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PinLogin(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PinLogin(...).copyWith(id: 12, name: "My name")
  /// ```
  PinLogin call({PinLoginAppEnum app, String phone, String pin, Device device});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPinLogin.copyWith(...)` or call `instanceOfPinLogin.copyWith.fieldName(value)` for a single field.
class _$PinLoginCWProxyImpl implements _$PinLoginCWProxy {
  const _$PinLoginCWProxyImpl(this._value);

  final PinLogin _value;

  @override
  PinLogin app(PinLoginAppEnum app) => call(app: app);

  @override
  PinLogin phone(String phone) => call(phone: phone);

  @override
  PinLogin pin(String pin) => call(pin: pin);

  @override
  PinLogin device(Device device) => call(device: device);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PinLogin(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PinLogin(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PinLogin call({
    Object? app = const $CopyWithPlaceholder(),
    Object? phone = const $CopyWithPlaceholder(),
    Object? pin = const $CopyWithPlaceholder(),
    Object? device = const $CopyWithPlaceholder(),
  }) {
    return PinLogin(
      app: app == const $CopyWithPlaceholder() || app == null
          ? _value.app
          // ignore: cast_nullable_to_non_nullable
          : app as PinLoginAppEnum,
      phone: phone == const $CopyWithPlaceholder() || phone == null
          ? _value.phone
          // ignore: cast_nullable_to_non_nullable
          : phone as String,
      pin: pin == const $CopyWithPlaceholder() || pin == null
          ? _value.pin
          // ignore: cast_nullable_to_non_nullable
          : pin as String,
      device: device == const $CopyWithPlaceholder() || device == null
          ? _value.device
          // ignore: cast_nullable_to_non_nullable
          : device as Device,
    );
  }
}

extension $PinLoginCopyWith on PinLogin {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPinLogin.copyWith(...)` or `instanceOfPinLogin.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PinLoginCWProxy get copyWith => _$PinLoginCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PinLogin _$PinLoginFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PinLogin', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['app', 'phone', 'pin', 'device']);
      final val = PinLogin(
        app: $checkedConvert(
          'app',
          (v) => $enumDecode(
            _$PinLoginAppEnumEnumMap,
            v,
            unknownValue: PinLoginAppEnum.unknownDefaultOpenApi,
          ),
        ),
        phone: $checkedConvert('phone', (v) => v as String),
        pin: $checkedConvert('pin', (v) => v as String),
        device: $checkedConvert(
          'device',
          (v) => Device.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$PinLoginToJson(PinLogin instance) => <String, dynamic>{
  'app': _$PinLoginAppEnumEnumMap[instance.app]!,
  'phone': instance.phone,
  'pin': instance.pin,
  'device': instance.device.toJson(),
};

const _$PinLoginAppEnumEnumMap = {
  PinLoginAppEnum.driver: 'driver',
  PinLoginAppEnum.laundry: 'laundry',
  PinLoginAppEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
