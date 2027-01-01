//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/name.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'public_config.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PublicConfig {
  /// Returns a new [PublicConfig] instance.
  PublicConfig({
    required this.maintenance,

    required this.maintenanceMessage,

    required this.minVersion,

    required this.supportWhatsApp,

    required this.supportHours,

    required this.termsVersion,

    required this.termsUrl,

    required this.privacyUrl,

    required this.bankilyEnabled,

    required this.bookingDays,
  });

  @JsonKey(name: r'maintenance', required: true, includeIfNull: false)
  final bool maintenance;

  @JsonKey(name: r'maintenanceMessage', required: true, includeIfNull: true)
  final Name? maintenanceMessage;

  /// Oldest version allowed, by app and platform. Older apps show the update screen.
  @JsonKey(name: r'minVersion', required: true, includeIfNull: false)
  final Map<String, Object> minVersion;

  @JsonKey(name: r'supportWhatsApp', required: true, includeIfNull: false)
  final String supportWhatsApp;

  @JsonKey(name: r'supportHours', required: true, includeIfNull: false)
  final String supportHours;

  @JsonKey(name: r'termsVersion', required: true, includeIfNull: false)
  final String termsVersion;

  @JsonKey(name: r'termsUrl', required: true, includeIfNull: false)
  final String termsUrl;

  @JsonKey(name: r'privacyUrl', required: true, includeIfNull: false)
  final String privacyUrl;

  @JsonKey(name: r'bankilyEnabled', required: true, includeIfNull: false)
  final bool bankilyEnabled;

  /// How many days ahead a pickup can be booked.
  @JsonKey(name: r'bookingDays', required: true, includeIfNull: false)
  final int bookingDays;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PublicConfig &&
          other.maintenance == maintenance &&
          other.maintenanceMessage == maintenanceMessage &&
          other.minVersion == minVersion &&
          other.supportWhatsApp == supportWhatsApp &&
          other.supportHours == supportHours &&
          other.termsVersion == termsVersion &&
          other.termsUrl == termsUrl &&
          other.privacyUrl == privacyUrl &&
          other.bankilyEnabled == bankilyEnabled &&
          other.bookingDays == bookingDays;

  @override
  int get hashCode =>
      maintenance.hashCode +
      (maintenanceMessage == null ? 0 : maintenanceMessage.hashCode) +
      minVersion.hashCode +
      supportWhatsApp.hashCode +
      supportHours.hashCode +
      termsVersion.hashCode +
      termsUrl.hashCode +
      privacyUrl.hashCode +
      bankilyEnabled.hashCode +
      bookingDays.hashCode;

  factory PublicConfig.fromJson(Map<String, dynamic> json) =>
      _$PublicConfigFromJson(json);

  Map<String, dynamic> toJson() => _$PublicConfigToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
