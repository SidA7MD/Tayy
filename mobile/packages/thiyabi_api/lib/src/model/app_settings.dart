//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/name.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'app_settings.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AppSettings {
  /// Returns a new [AppSettings] instance.
  AppSettings({
    required this.maintenance,

    required this.maintenanceMessage,

    required this.bookingOpen,

    required this.bookingDays,

    required this.minVersion,

    required this.deliveryFee,

    required this.freeDeliveryFrom,

    required this.minimumOrder,

    required this.averagePiecesPerBag,

    required this.claimWindowHours,

    required this.supportWhatsApp,

    required this.supportHours,

    required this.bankilyEnabled,
  });

  @JsonKey(name: r'maintenance', required: true, includeIfNull: false)
  final bool maintenance;

  @JsonKey(name: r'maintenanceMessage', required: true, includeIfNull: true)
  final Name? maintenanceMessage;

  @JsonKey(name: r'bookingOpen', required: true, includeIfNull: false)
  final bool bookingOpen;

  @JsonKey(name: r'bookingDays', required: true, includeIfNull: false)
  final int bookingDays;

  @JsonKey(name: r'minVersion', required: true, includeIfNull: false)
  final Map<String, Object> minVersion;

  // minimum: 0
  @JsonKey(name: r'deliveryFee', required: true, includeIfNull: false)
  final int deliveryFee;

  // minimum: 0
  @JsonKey(name: r'freeDeliveryFrom', required: true, includeIfNull: true)
  final int? freeDeliveryFrom;

  // minimum: 0
  @JsonKey(name: r'minimumOrder', required: true, includeIfNull: false)
  final int minimumOrder;

  @JsonKey(name: r'averagePiecesPerBag', required: true, includeIfNull: false)
  final int averagePiecesPerBag;

  @JsonKey(name: r'claimWindowHours', required: true, includeIfNull: false)
  final int claimWindowHours;

  @JsonKey(name: r'supportWhatsApp', required: true, includeIfNull: false)
  final String supportWhatsApp;

  @JsonKey(name: r'supportHours', required: true, includeIfNull: false)
  final String supportHours;

  @JsonKey(name: r'bankilyEnabled', required: true, includeIfNull: false)
  final bool bankilyEnabled;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppSettings &&
          other.maintenance == maintenance &&
          other.maintenanceMessage == maintenanceMessage &&
          other.bookingOpen == bookingOpen &&
          other.bookingDays == bookingDays &&
          other.minVersion == minVersion &&
          other.deliveryFee == deliveryFee &&
          other.freeDeliveryFrom == freeDeliveryFrom &&
          other.minimumOrder == minimumOrder &&
          other.averagePiecesPerBag == averagePiecesPerBag &&
          other.claimWindowHours == claimWindowHours &&
          other.supportWhatsApp == supportWhatsApp &&
          other.supportHours == supportHours &&
          other.bankilyEnabled == bankilyEnabled;

  @override
  int get hashCode =>
      maintenance.hashCode +
      (maintenanceMessage == null ? 0 : maintenanceMessage.hashCode) +
      bookingOpen.hashCode +
      bookingDays.hashCode +
      minVersion.hashCode +
      deliveryFee.hashCode +
      (freeDeliveryFrom == null ? 0 : freeDeliveryFrom.hashCode) +
      minimumOrder.hashCode +
      averagePiecesPerBag.hashCode +
      claimWindowHours.hashCode +
      supportWhatsApp.hashCode +
      supportHours.hashCode +
      bankilyEnabled.hashCode;

  factory AppSettings.fromJson(Map<String, dynamic> json) =>
      _$AppSettingsFromJson(json);

  Map<String, dynamic> toJson() => _$AppSettingsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
