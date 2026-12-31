//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'customer_update.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CustomerUpdate {
  /// Returns a new [CustomerUpdate] instance.
  CustomerUpdate({
    this.fullName,

    this.zoneId,

    this.locale,

    this.pushOrders,

    this.pushOffers,
  });

  @JsonKey(name: r'fullName', required: false, includeIfNull: false)
  final String? fullName;

  @JsonKey(name: r'zoneId', required: false, includeIfNull: false)
  final String? zoneId;

  @JsonKey(
    name: r'locale',
    required: false,
    includeIfNull: false,
    unknownEnumValue: CustomerUpdateLocaleEnum.unknownDefaultOpenApi,
  )
  final CustomerUpdateLocaleEnum? locale;

  @JsonKey(name: r'pushOrders', required: false, includeIfNull: false)
  final bool? pushOrders;

  @JsonKey(name: r'pushOffers', required: false, includeIfNull: false)
  final bool? pushOffers;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CustomerUpdate &&
          other.fullName == fullName &&
          other.zoneId == zoneId &&
          other.locale == locale &&
          other.pushOrders == pushOrders &&
          other.pushOffers == pushOffers;

  @override
  int get hashCode =>
      fullName.hashCode +
      zoneId.hashCode +
      locale.hashCode +
      pushOrders.hashCode +
      pushOffers.hashCode;

  factory CustomerUpdate.fromJson(Map<String, dynamic> json) =>
      _$CustomerUpdateFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerUpdateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum CustomerUpdateLocaleEnum {
  @JsonValue(r'ar')
  ar(r'ar'),
  @JsonValue(r'fr')
  fr(r'fr'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const CustomerUpdateLocaleEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
