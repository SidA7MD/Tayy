//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/name.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'category_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CategoryInput {
  /// Returns a new [CategoryInput] instance.
  CategoryInput({
    required this.code,

    required this.name,

    required this.icon,

    this.isActive,
  });

  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final Name name;

  @JsonKey(name: r'icon', required: true, includeIfNull: false)
  final String icon;

  @JsonKey(name: r'isActive', required: false, includeIfNull: false)
  final bool? isActive;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoryInput &&
          other.code == code &&
          other.name == name &&
          other.icon == icon &&
          other.isActive == isActive;

  @override
  int get hashCode =>
      code.hashCode + name.hashCode + icon.hashCode + isActive.hashCode;

  factory CategoryInput.fromJson(Map<String, dynamic> json) =>
      _$CategoryInputFromJson(json);

  Map<String, dynamic> toJson() => _$CategoryInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
