//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'receive_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ReceiveInput {
  /// Returns a new [ReceiveInput] instance.
  ReceiveInput({required this.bagLetters});

  @JsonKey(name: r'bagLetters', required: true, includeIfNull: false)
  final List<String> bagLetters;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReceiveInput && other.bagLetters == bagLetters;

  @override
  int get hashCode => bagLetters.hashCode;

  factory ReceiveInput.fromJson(Map<String, dynamic> json) =>
      _$ReceiveInputFromJson(json);

  Map<String, dynamic> toJson() => _$ReceiveInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
