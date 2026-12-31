// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'push_registration.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PushRegistrationCWProxy {
  PushRegistration pushToken(String pushToken);

  PushRegistration platform(PushRegistrationPlatformEnum platform);

  PushRegistration appVersion(String appVersion);

  PushRegistration locale(PushRegistrationLocaleEnum locale);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PushRegistration(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PushRegistration(...).copyWith(id: 12, name: "My name")
  /// ```
  PushRegistration call({
    String pushToken,
    PushRegistrationPlatformEnum platform,
    String appVersion,
    PushRegistrationLocaleEnum locale,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPushRegistration.copyWith(...)` or call `instanceOfPushRegistration.copyWith.fieldName(value)` for a single field.
class _$PushRegistrationCWProxyImpl implements _$PushRegistrationCWProxy {
  const _$PushRegistrationCWProxyImpl(this._value);

  final PushRegistration _value;

  @override
  PushRegistration pushToken(String pushToken) => call(pushToken: pushToken);

  @override
  PushRegistration platform(PushRegistrationPlatformEnum platform) =>
      call(platform: platform);

  @override
  PushRegistration appVersion(String appVersion) =>
      call(appVersion: appVersion);

  @override
  PushRegistration locale(PushRegistrationLocaleEnum locale) =>
      call(locale: locale);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PushRegistration(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PushRegistration(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PushRegistration call({
    Object? pushToken = const $CopyWithPlaceholder(),
    Object? platform = const $CopyWithPlaceholder(),
    Object? appVersion = const $CopyWithPlaceholder(),
    Object? locale = const $CopyWithPlaceholder(),
  }) {
    return PushRegistration(
      pushToken: pushToken == const $CopyWithPlaceholder() || pushToken == null
          ? _value.pushToken
          // ignore: cast_nullable_to_non_nullable
          : pushToken as String,
      platform: platform == const $CopyWithPlaceholder() || platform == null
          ? _value.platform
          // ignore: cast_nullable_to_non_nullable
          : platform as PushRegistrationPlatformEnum,
      appVersion:
          appVersion == const $CopyWithPlaceholder() || appVersion == null
          ? _value.appVersion
          // ignore: cast_nullable_to_non_nullable
          : appVersion as String,
      locale: locale == const $CopyWithPlaceholder() || locale == null
          ? _value.locale
          // ignore: cast_nullable_to_non_nullable
          : locale as PushRegistrationLocaleEnum,
    );
  }
}

extension $PushRegistrationCopyWith on PushRegistration {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPushRegistration.copyWith(...)` or `instanceOfPushRegistration.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PushRegistrationCWProxy get copyWith => _$PushRegistrationCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PushRegistration _$PushRegistrationFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PushRegistration', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['pushToken', 'platform', 'appVersion', 'locale'],
      );
      final val = PushRegistration(
        pushToken: $checkedConvert('pushToken', (v) => v as String),
        platform: $checkedConvert(
          'platform',
          (v) => $enumDecode(
            _$PushRegistrationPlatformEnumEnumMap,
            v,
            unknownValue: PushRegistrationPlatformEnum.unknownDefaultOpenApi,
          ),
        ),
        appVersion: $checkedConvert('appVersion', (v) => v as String),
        locale: $checkedConvert(
          'locale',
          (v) => $enumDecode(
            _$PushRegistrationLocaleEnumEnumMap,
            v,
            unknownValue: PushRegistrationLocaleEnum.unknownDefaultOpenApi,
          ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$PushRegistrationToJson(PushRegistration instance) =>
    <String, dynamic>{
      'pushToken': instance.pushToken,
      'platform': _$PushRegistrationPlatformEnumEnumMap[instance.platform]!,
      'appVersion': instance.appVersion,
      'locale': _$PushRegistrationLocaleEnumEnumMap[instance.locale]!,
    };

const _$PushRegistrationPlatformEnumEnumMap = {
  PushRegistrationPlatformEnum.android: 'android',
  PushRegistrationPlatformEnum.ios: 'ios',
  PushRegistrationPlatformEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$PushRegistrationLocaleEnumEnumMap = {
  PushRegistrationLocaleEnum.ar: 'ar',
  PushRegistrationLocaleEnum.fr: 'fr',
  PushRegistrationLocaleEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
