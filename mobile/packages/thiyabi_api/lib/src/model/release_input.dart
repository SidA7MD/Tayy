//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'release_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ReleaseInput {
  /// Returns a new [ReleaseInput] instance.
  ReleaseInput({this.note});

  @JsonKey(name: r'note', required: false, includeIfNull: false)
  final String? note;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is ReleaseInput && other.note == note;

  @override
  int get hashCode => (note == null ? 0 : note.hashCode);

  factory ReleaseInput.fromJson(Map<String, dynamic> json) =>
      _$ReleaseInputFromJson(json);

  Map<String, dynamic> toJson() => _$ReleaseInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
