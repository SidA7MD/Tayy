//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'handover.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Handover {
  /// Returns a new [Handover] instance.
  Handover({
    required this.id,

    required this.driverName,

    required this.expected,

    required this.declared,

    required this.counted,

    required this.difference,

    required this.status,

    required this.declaredAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'driverName', required: true, includeIfNull: false)
  final String driverName;

  // minimum: 0
  @JsonKey(name: r'expected', required: true, includeIfNull: false)
  final int expected;

  // minimum: 0
  @JsonKey(name: r'declared', required: true, includeIfNull: false)
  final int declared;

  // minimum: 0
  @JsonKey(name: r'counted', required: true, includeIfNull: true)
  final int? counted;

  @JsonKey(name: r'difference', required: true, includeIfNull: true)
  final int? difference;

  @JsonKey(
    name: r'status',
    required: true,
    includeIfNull: false,
    unknownEnumValue: HandoverStatusEnum.unknownDefaultOpenApi,
  )
  final HandoverStatusEnum status;

  @JsonKey(name: r'declaredAt', required: true, includeIfNull: false)
  final DateTime declaredAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Handover &&
          other.id == id &&
          other.driverName == driverName &&
          other.expected == expected &&
          other.declared == declared &&
          other.counted == counted &&
          other.difference == difference &&
          other.status == status &&
          other.declaredAt == declaredAt;

  @override
  int get hashCode =>
      id.hashCode +
      driverName.hashCode +
      expected.hashCode +
      declared.hashCode +
      (counted == null ? 0 : counted.hashCode) +
      (difference == null ? 0 : difference.hashCode) +
      status.hashCode +
      declaredAt.hashCode;

  factory Handover.fromJson(Map<String, dynamic> json) =>
      _$HandoverFromJson(json);

  Map<String, dynamic> toJson() => _$HandoverToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum HandoverStatusEnum {
  @JsonValue(r'declared')
  declared(r'declared'),
  @JsonValue(r'confirmed')
  confirmed(r'confirmed'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const HandoverStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
