//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/zone.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'customer.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Customer {
  /// Returns a new [Customer] instance.
  Customer({
    required this.id,

    required this.fullName,

    required this.phone,

    required this.zone,

    required this.locale,

    required this.pushOrders,

    required this.pushOffers,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'fullName', required: true, includeIfNull: false)
  final String fullName;

  @JsonKey(name: r'phone', required: true, includeIfNull: false)
  final String phone;

  @JsonKey(name: r'zone', required: true, includeIfNull: false)
  final Zone zone;

  @JsonKey(
    name: r'locale',
    required: true,
    includeIfNull: false,
    unknownEnumValue: CustomerLocaleEnum.unknownDefaultOpenApi,
  )
  final CustomerLocaleEnum locale;

  @JsonKey(name: r'pushOrders', required: true, includeIfNull: false)
  final bool pushOrders;

  @JsonKey(name: r'pushOffers', required: true, includeIfNull: false)
  final bool pushOffers;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Customer &&
          other.id == id &&
          other.fullName == fullName &&
          other.phone == phone &&
          other.zone == zone &&
          other.locale == locale &&
          other.pushOrders == pushOrders &&
          other.pushOffers == pushOffers;

  @override
  int get hashCode =>
      id.hashCode +
      fullName.hashCode +
      phone.hashCode +
      zone.hashCode +
      locale.hashCode +
      pushOrders.hashCode +
      pushOffers.hashCode;

  factory Customer.fromJson(Map<String, dynamic> json) =>
      _$CustomerFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum CustomerLocaleEnum {
  @JsonValue(r'ar')
  ar(r'ar'),
  @JsonValue(r'fr')
  fr(r'fr'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const CustomerLocaleEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
