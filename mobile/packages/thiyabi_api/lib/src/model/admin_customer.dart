//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_customer.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminCustomer {
  /// Returns a new [AdminCustomer] instance.
  AdminCustomer({
    required this.id,

    required this.fullName,

    required this.phone,

    required this.zone,

    required this.orders,

    required this.spent,

    required this.openIssues,

    required this.status,

    required this.createdAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'fullName', required: true, includeIfNull: false)
  final String fullName;

  @JsonKey(name: r'phone', required: true, includeIfNull: false)
  final String phone;

  @JsonKey(name: r'zone', required: true, includeIfNull: false)
  final String zone;

  @JsonKey(name: r'orders', required: true, includeIfNull: false)
  final int orders;

  // minimum: 0
  @JsonKey(name: r'spent', required: true, includeIfNull: false)
  final int spent;

  @JsonKey(name: r'openIssues', required: true, includeIfNull: false)
  final int openIssues;

  @JsonKey(
    name: r'status',
    required: true,
    includeIfNull: false,
    unknownEnumValue: AdminCustomerStatusEnum.unknownDefaultOpenApi,
  )
  final AdminCustomerStatusEnum status;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminCustomer &&
          other.id == id &&
          other.fullName == fullName &&
          other.phone == phone &&
          other.zone == zone &&
          other.orders == orders &&
          other.spent == spent &&
          other.openIssues == openIssues &&
          other.status == status &&
          other.createdAt == createdAt;

  @override
  int get hashCode =>
      id.hashCode +
      fullName.hashCode +
      phone.hashCode +
      zone.hashCode +
      orders.hashCode +
      spent.hashCode +
      openIssues.hashCode +
      status.hashCode +
      createdAt.hashCode;

  factory AdminCustomer.fromJson(Map<String, dynamic> json) =>
      _$AdminCustomerFromJson(json);

  Map<String, dynamic> toJson() => _$AdminCustomerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AdminCustomerStatusEnum {
  @JsonValue(r'active')
  active(r'active'),
  @JsonValue(r'blocked')
  blocked(r'blocked'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const AdminCustomerStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
