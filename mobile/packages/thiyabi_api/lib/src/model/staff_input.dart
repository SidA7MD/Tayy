//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'staff_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class StaffInput {
  /// Returns a new [StaffInput] instance.
  StaffInput({required this.fullName, required this.phone});

  @JsonKey(name: r'fullName', required: true, includeIfNull: false)
  final String fullName;

  @JsonKey(name: r'phone', required: true, includeIfNull: false)
  final String phone;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StaffInput && other.fullName == fullName && other.phone == phone;

  @override
  int get hashCode => fullName.hashCode + phone.hashCode;

  factory StaffInput.fromJson(Map<String, dynamic> json) =>
      _$StaffInputFromJson(json);

  Map<String, dynamic> toJson() => _$StaffInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
