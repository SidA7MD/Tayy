// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DeviceCWProxy {
  Device name(String name);

  Device platform(DevicePlatformEnum platform);

  Device appVersion(String appVersion);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Device(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Device(...).copyWith(id: 12, name: "My name")
  /// ```
  Device call({String name, DevicePlatformEnum platform, String appVersion});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfDevice.copyWith(...)` or call `instanceOfDevice.copyWith.fieldName(value)` for a single field.
class _$DeviceCWProxyImpl implements _$DeviceCWProxy {
  const _$DeviceCWProxyImpl(this._value);

  final Device _value;

  @override
  Device name(String name) => call(name: name);

  @override
  Device platform(DevicePlatformEnum platform) => call(platform: platform);

  @override
  Device appVersion(String appVersion) => call(appVersion: appVersion);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Device(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Device(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  Device call({
    Object? name = const $CopyWithPlaceholder(),
    Object? platform = const $CopyWithPlaceholder(),
    Object? appVersion = const $CopyWithPlaceholder(),
  }) {
    return Device(
      name: name == const $CopyWithPlaceholder() || name == null
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      platform: platform == const $CopyWithPlaceholder() || platform == null
          ? _value.platform
          // ignore: cast_nullable_to_non_nullable
          : platform as DevicePlatformEnum,
      appVersion:
          appVersion == const $CopyWithPlaceholder() || appVersion == null
          ? _value.appVersion
          // ignore: cast_nullable_to_non_nullable
          : appVersion as String,
    );
  }
}

extension $DeviceCopyWith on Device {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfDevice.copyWith(...)` or `instanceOfDevice.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DeviceCWProxy get copyWith => _$DeviceCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Device _$DeviceFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Device', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['name', 'platform', 'appVersion']);
      final val = Device(
        name: $checkedConvert('name', (v) => v as String),
        platform: $checkedConvert(
          'platform',
          (v) => $enumDecode(
            _$DevicePlatformEnumEnumMap,
            v,
            unknownValue: DevicePlatformEnum.unknownDefaultOpenApi,
          ),
        ),
        appVersion: $checkedConvert('appVersion', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$DeviceToJson(Device instance) => <String, dynamic>{
  'name': instance.name,
  'platform': _$DevicePlatformEnumEnumMap[instance.platform]!,
  'appVersion': instance.appVersion,
};

const _$DevicePlatformEnumEnumMap = {
  DevicePlatformEnum.android: 'android',
  DevicePlatformEnum.ios: 'ios',
  DevicePlatformEnum.web: 'web',
  DevicePlatformEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
