//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'duty.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Duty {
  /// Returns a new [Duty] instance.
  Duty({required this.onDuty});

  @JsonKey(name: r'onDuty', required: true, includeIfNull: false)
  final bool onDuty;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Duty && other.onDuty == onDuty;

  @override
  int get hashCode => onDuty.hashCode;

  factory Duty.fromJson(Map<String, dynamic> json) => _$DutyFromJson(json);

  Map<String, dynamic> toJson() => _$DutyToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
