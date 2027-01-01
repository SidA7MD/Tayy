//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'handover_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class HandoverInput {
  /// Returns a new [HandoverInput] instance.
  HandoverInput({required this.declared});

  // minimum: 0
  @JsonKey(name: r'declared', required: true, includeIfNull: false)
  final int declared;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HandoverInput && other.declared == declared;

  @override
  int get hashCode => declared.hashCode;

  factory HandoverInput.fromJson(Map<String, dynamic> json) =>
      _$HandoverInputFromJson(json);

  Map<String, dynamic> toJson() => _$HandoverInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
