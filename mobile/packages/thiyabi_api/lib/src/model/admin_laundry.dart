//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/name.dart';
import 'package:thiyabi_api/src/model/point.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_laundry.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminLaundry {
  /// Returns a new [AdminLaundry] instance.
  AdminLaundry({
    required this.id,

    required this.name,

    required this.phone,

    required this.addressLine,

    required this.location,

    required this.dailyCapacity,

    required this.load,

    required this.acceptingJobs,

    required this.contractSignedOn,

    required this.payoutPhone,

    required this.status,

    required this.owed,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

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

  /// Pieces it has to wash now.
  @JsonKey(name: r'load', required: true, includeIfNull: false)
  final int load;

  @JsonKey(name: r'acceptingJobs', required: true, includeIfNull: false)
  final bool acceptingJobs;

  @JsonKey(name: r'contractSignedOn', required: true, includeIfNull: true)
  final DateTime? contractSignedOn;

  @JsonKey(name: r'payoutPhone', required: true, includeIfNull: true)
  final String? payoutPhone;

  @JsonKey(
    name: r'status',
    required: true,
    includeIfNull: false,
    unknownEnumValue: AdminLaundryStatusEnum.unknownDefaultOpenApi,
  )
  final AdminLaundryStatusEnum status;

  // minimum: 0
  @JsonKey(name: r'owed', required: true, includeIfNull: false)
  final int owed;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminLaundry &&
          other.id == id &&
          other.name == name &&
          other.phone == phone &&
          other.addressLine == addressLine &&
          other.location == location &&
          other.dailyCapacity == dailyCapacity &&
          other.load == load &&
          other.acceptingJobs == acceptingJobs &&
          other.contractSignedOn == contractSignedOn &&
          other.payoutPhone == payoutPhone &&
          other.status == status &&
          other.owed == owed;

  @override
  int get hashCode =>
      id.hashCode +
      name.hashCode +
      phone.hashCode +
      addressLine.hashCode +
      location.hashCode +
      dailyCapacity.hashCode +
      load.hashCode +
      acceptingJobs.hashCode +
      (contractSignedOn == null ? 0 : contractSignedOn.hashCode) +
      (payoutPhone == null ? 0 : payoutPhone.hashCode) +
      status.hashCode +
      owed.hashCode;

  factory AdminLaundry.fromJson(Map<String, dynamic> json) =>
      _$AdminLaundryFromJson(json);

  Map<String, dynamic> toJson() => _$AdminLaundryToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AdminLaundryStatusEnum {
  @JsonValue(r'active')
  active(r'active'),
  @JsonValue(r'paused')
  paused(r'paused'),
  @JsonValue(r'ended')
  ended(r'ended'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const AdminLaundryStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
