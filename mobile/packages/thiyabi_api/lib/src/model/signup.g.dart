// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'signup.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SignupCWProxy {
  Signup signupToken(String signupToken);

  Signup fullName(String fullName);

  Signup zoneId(String zoneId);

  Signup acceptedTermsVersion(String acceptedTermsVersion);

  Signup locale(SignupLocaleEnum locale);

  Signup device(Device device);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Signup(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Signup(...).copyWith(id: 12, name: "My name")
  /// ```
  Signup call({
    String signupToken,
    String fullName,
    String zoneId,
    String acceptedTermsVersion,
    SignupLocaleEnum locale,
    Device device,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfSignup.copyWith(...)` or call `instanceOfSignup.copyWith.fieldName(value)` for a single field.
class _$SignupCWProxyImpl implements _$SignupCWProxy {
  const _$SignupCWProxyImpl(this._value);

  final Signup _value;

  @override
  Signup signupToken(String signupToken) => call(signupToken: signupToken);

  @override
  Signup fullName(String fullName) => call(fullName: fullName);

  @override
  Signup zoneId(String zoneId) => call(zoneId: zoneId);

  @override
  Signup acceptedTermsVersion(String acceptedTermsVersion) =>
      call(acceptedTermsVersion: acceptedTermsVersion);

  @override
  Signup locale(SignupLocaleEnum locale) => call(locale: locale);

  @override
  Signup device(Device device) => call(device: device);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Signup(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Signup(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  Signup call({
    Object? signupToken = const $CopyWithPlaceholder(),
    Object? fullName = const $CopyWithPlaceholder(),
    Object? zoneId = const $CopyWithPlaceholder(),
    Object? acceptedTermsVersion = const $CopyWithPlaceholder(),
    Object? locale = const $CopyWithPlaceholder(),
    Object? device = const $CopyWithPlaceholder(),
  }) {
    return Signup(
      signupToken:
          signupToken == const $CopyWithPlaceholder() || signupToken == null
          ? _value.signupToken
          // ignore: cast_nullable_to_non_nullable
          : signupToken as String,
      fullName: fullName == const $CopyWithPlaceholder() || fullName == null
          ? _value.fullName
          // ignore: cast_nullable_to_non_nullable
          : fullName as String,
      zoneId: zoneId == const $CopyWithPlaceholder() || zoneId == null
          ? _value.zoneId
          // ignore: cast_nullable_to_non_nullable
          : zoneId as String,
      acceptedTermsVersion:
          acceptedTermsVersion == const $CopyWithPlaceholder() ||
              acceptedTermsVersion == null
          ? _value.acceptedTermsVersion
          // ignore: cast_nullable_to_non_nullable
          : acceptedTermsVersion as String,
      locale: locale == const $CopyWithPlaceholder() || locale == null
          ? _value.locale
          // ignore: cast_nullable_to_non_nullable
          : locale as SignupLocaleEnum,
      device: device == const $CopyWithPlaceholder() || device == null
          ? _value.device
          // ignore: cast_nullable_to_non_nullable
          : device as Device,
    );
  }
}

extension $SignupCopyWith on Signup {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfSignup.copyWith(...)` or `instanceOfSignup.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SignupCWProxy get copyWith => _$SignupCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Signup _$SignupFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Signup', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'signupToken',
          'fullName',
          'zoneId',
          'acceptedTermsVersion',
          'locale',
          'device',
        ],
      );
      final val = Signup(
        signupToken: $checkedConvert('signupToken', (v) => v as String),
        fullName: $checkedConvert('fullName', (v) => v as String),
        zoneId: $checkedConvert('zoneId', (v) => v as String),
        acceptedTermsVersion: $checkedConvert(
          'acceptedTermsVersion',
          (v) => v as String,
        ),
        locale: $checkedConvert(
          'locale',
          (v) => $enumDecode(
            _$SignupLocaleEnumEnumMap,
            v,
            unknownValue: SignupLocaleEnum.unknownDefaultOpenApi,
          ),
        ),
        device: $checkedConvert(
          'device',
          (v) => Device.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$SignupToJson(Signup instance) => <String, dynamic>{
  'signupToken': instance.signupToken,
  'fullName': instance.fullName,
  'zoneId': instance.zoneId,
  'acceptedTermsVersion': instance.acceptedTermsVersion,
  'locale': _$SignupLocaleEnumEnumMap[instance.locale]!,
  'device': instance.device.toJson(),
};

const _$SignupLocaleEnumEnumMap = {
  SignupLocaleEnum.ar: 'ar',
  SignupLocaleEnum.fr: 'fr',
  SignupLocaleEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
