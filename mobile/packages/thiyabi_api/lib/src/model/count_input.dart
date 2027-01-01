//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/item_input.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'count_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CountInput {
  /// Returns a new [CountInput] instance.
  CountInput({required this.items, this.note});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<ItemInput> items;

  @JsonKey(name: r'note', required: false, includeIfNull: false)
  final String? note;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CountInput && other.items == items && other.note == note;

  @override
  int get hashCode => items.hashCode + (note == null ? 0 : note.hashCode);

  factory CountInput.fromJson(Map<String, dynamic> json) =>
      _$CountInputFromJson(json);

  Map<String, dynamic> toJson() => _$CountInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
