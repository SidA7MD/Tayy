// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_config.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PublicConfigCWProxy {
  PublicConfig maintenance(bool maintenance);

  PublicConfig maintenanceMessage(Name? maintenanceMessage);

  PublicConfig minVersion(Map<String, Object> minVersion);

  PublicConfig supportWhatsApp(String supportWhatsApp);

  PublicConfig supportHours(String supportHours);

  PublicConfig termsVersion(String termsVersion);

  PublicConfig termsUrl(String termsUrl);

  PublicConfig privacyUrl(String privacyUrl);

  PublicConfig bankilyEnabled(bool bankilyEnabled);

  PublicConfig bookingDays(int bookingDays);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicConfig(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicConfig(...).copyWith(id: 12, name: "My name")
  /// ```
  PublicConfig call({
    bool maintenance,
    Name? maintenanceMessage,
    Map<String, Object> minVersion,
    String supportWhatsApp,
    String supportHours,
    String termsVersion,
    String termsUrl,
    String privacyUrl,
    bool bankilyEnabled,
    int bookingDays,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPublicConfig.copyWith(...)` or call `instanceOfPublicConfig.copyWith.fieldName(value)` for a single field.
class _$PublicConfigCWProxyImpl implements _$PublicConfigCWProxy {
  const _$PublicConfigCWProxyImpl(this._value);

  final PublicConfig _value;

  @override
  PublicConfig maintenance(bool maintenance) => call(maintenance: maintenance);

  @override
  PublicConfig maintenanceMessage(Name? maintenanceMessage) =>
      call(maintenanceMessage: maintenanceMessage);

  @override
  PublicConfig minVersion(Map<String, Object> minVersion) =>
      call(minVersion: minVersion);

  @override
  PublicConfig supportWhatsApp(String supportWhatsApp) =>
      call(supportWhatsApp: supportWhatsApp);

  @override
  PublicConfig supportHours(String supportHours) =>
      call(supportHours: supportHours);

  @override
  PublicConfig termsVersion(String termsVersion) =>
      call(termsVersion: termsVersion);

  @override
  PublicConfig termsUrl(String termsUrl) => call(termsUrl: termsUrl);

  @override
  PublicConfig privacyUrl(String privacyUrl) => call(privacyUrl: privacyUrl);

  @override
  PublicConfig bankilyEnabled(bool bankilyEnabled) =>
      call(bankilyEnabled: bankilyEnabled);

  @override
  PublicConfig bookingDays(int bookingDays) => call(bookingDays: bookingDays);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicConfig(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicConfig(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PublicConfig call({
    Object? maintenance = const $CopyWithPlaceholder(),
    Object? maintenanceMessage = const $CopyWithPlaceholder(),
    Object? minVersion = const $CopyWithPlaceholder(),
    Object? supportWhatsApp = const $CopyWithPlaceholder(),
    Object? supportHours = const $CopyWithPlaceholder(),
    Object? termsVersion = const $CopyWithPlaceholder(),
    Object? termsUrl = const $CopyWithPlaceholder(),
    Object? privacyUrl = const $CopyWithPlaceholder(),
    Object? bankilyEnabled = const $CopyWithPlaceholder(),
    Object? bookingDays = const $CopyWithPlaceholder(),
  }) {
    return PublicConfig(
      maintenance:
          maintenance == const $CopyWithPlaceholder() || maintenance == null
          ? _value.maintenance
          // ignore: cast_nullable_to_non_nullable
          : maintenance as bool,
      maintenanceMessage: maintenanceMessage == const $CopyWithPlaceholder()
          ? _value.maintenanceMessage
          // ignore: cast_nullable_to_non_nullable
          : maintenanceMessage as Name?,
      minVersion:
          minVersion == const $CopyWithPlaceholder() || minVersion == null
          ? _value.minVersion
          // ignore: cast_nullable_to_non_nullable
          : minVersion as Map<String, Object>,
      supportWhatsApp:
          supportWhatsApp == const $CopyWithPlaceholder() ||
              supportWhatsApp == null
          ? _value.supportWhatsApp
          // ignore: cast_nullable_to_non_nullable
          : supportWhatsApp as String,
      supportHours:
          supportHours == const $CopyWithPlaceholder() || supportHours == null
          ? _value.supportHours
          // ignore: cast_nullable_to_non_nullable
          : supportHours as String,
      termsVersion:
          termsVersion == const $CopyWithPlaceholder() || termsVersion == null
          ? _value.termsVersion
          // ignore: cast_nullable_to_non_nullable
          : termsVersion as String,
      termsUrl: termsUrl == const $CopyWithPlaceholder() || termsUrl == null
          ? _value.termsUrl
          // ignore: cast_nullable_to_non_nullable
          : termsUrl as String,
      privacyUrl:
          privacyUrl == const $CopyWithPlaceholder() || privacyUrl == null
          ? _value.privacyUrl
          // ignore: cast_nullable_to_non_nullable
          : privacyUrl as String,
      bankilyEnabled:
          bankilyEnabled == const $CopyWithPlaceholder() ||
              bankilyEnabled == null
          ? _value.bankilyEnabled
          // ignore: cast_nullable_to_non_nullable
          : bankilyEnabled as bool,
      bookingDays:
          bookingDays == const $CopyWithPlaceholder() || bookingDays == null
          ? _value.bookingDays
          // ignore: cast_nullable_to_non_nullable
          : bookingDays as int,
    );
  }
}

extension $PublicConfigCopyWith on PublicConfig {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPublicConfig.copyWith(...)` or `instanceOfPublicConfig.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PublicConfigCWProxy get copyWith => _$PublicConfigCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PublicConfig _$PublicConfigFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PublicConfig', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'maintenance',
          'maintenanceMessage',
          'minVersion',
          'supportWhatsApp',
          'supportHours',
          'termsVersion',
          'termsUrl',
          'privacyUrl',
          'bankilyEnabled',
          'bookingDays',
        ],
      );
      final val = PublicConfig(
        maintenance: $checkedConvert('maintenance', (v) => v as bool),
        maintenanceMessage: $checkedConvert(
          'maintenanceMessage',
          (v) => v == null ? null : Name.fromJson(v as Map<String, dynamic>),
        ),
        minVersion: $checkedConvert(
          'minVersion',
          (v) => (v as Map<String, dynamic>).map(
            (k, e) => MapEntry(k, e as Object),
          ),
        ),
        supportWhatsApp: $checkedConvert('supportWhatsApp', (v) => v as String),
        supportHours: $checkedConvert('supportHours', (v) => v as String),
        termsVersion: $checkedConvert('termsVersion', (v) => v as String),
        termsUrl: $checkedConvert('termsUrl', (v) => v as String),
        privacyUrl: $checkedConvert('privacyUrl', (v) => v as String),
        bankilyEnabled: $checkedConvert('bankilyEnabled', (v) => v as bool),
        bookingDays: $checkedConvert('bookingDays', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$PublicConfigToJson(PublicConfig instance) =>
    <String, dynamic>{
      'maintenance': instance.maintenance,
      'maintenanceMessage': instance.maintenanceMessage?.toJson(),
      'minVersion': instance.minVersion,
      'supportWhatsApp': instance.supportWhatsApp,
      'supportHours': instance.supportHours,
      'termsVersion': instance.termsVersion,
      'termsUrl': instance.termsUrl,
      'privacyUrl': instance.privacyUrl,
      'bankilyEnabled': instance.bankilyEnabled,
      'bookingDays': instance.bookingDays,
    };
