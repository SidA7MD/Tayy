//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/name.dart';
import 'package:thiyabi_api/src/model/point.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_laundry_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminLaundryInput {
  /// Returns a new [AdminLaundryInput] instance.
  AdminLaundryInput({
    required this.name,

    required this.phone,

    required this.addressLine,

    required this.location,

    required this.dailyCapacity,

    this.contractSignedOn,

    this.payoutPhone,

    this.status,
  });

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final Name name;

  @JsonKey(name: r'phone', required: true, includeIfNull: false)
  final String phone;

  @JsonKey(name: r'addressLine', required: true, includeIfNull: false)
  final String addressLine;

  @JsonKey(name: r'location', required: true, includeIfNull: false)
  final Point location;

  @JsonKey(name: r'dailyCapacity', required: true, includeIfNull: false)
  final int dailyCapacity;

  @JsonKey(name: r'contractSignedOn', required: false, includeIfNull: false)
  final DateTime? contractSignedOn;

  @JsonKey(name: r'payoutPhone', required: false, includeIfNull: false)
  final String? payoutPhone;

  @JsonKey(
    name: r'status',
    required: false,
    includeIfNull: false,
    unknownEnumValue: AdminLaundryInputStatusEnum.unknownDefaultOpenApi,
  )
  final AdminLaundryInputStatusEnum? status;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminLaundryInput &&
          other.name == name &&
          other.phone == phone &&
          other.addressLine == addressLine &&
          other.location == location &&
          other.dailyCapacity == dailyCapacity &&
          other.contractSignedOn == contractSignedOn &&
          other.payoutPhone == payoutPhone &&
          other.status == status;

  @override
  int get hashCode =>
      name.hashCode +
      phone.hashCode +
      addressLine.hashCode +
      location.hashCode +
      dailyCapacity.hashCode +
      (contractSignedOn == null ? 0 : contractSignedOn.hashCode) +
      (payoutPhone == null ? 0 : payoutPhone.hashCode) +
      status.hashCode;

  factory AdminLaundryInput.fromJson(Map<String, dynamic> json) =>
      _$AdminLaundryInputFromJson(json);

  Map<String, dynamic> toJson() => _$AdminLaundryInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AdminLaundryInputStatusEnum {
  @JsonValue(r'active')
  active(r'active'),
  @JsonValue(r'paused')
  paused(r'paused'),
  @JsonValue(r'ended')
  ended(r'ended'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const AdminLaundryInputStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
