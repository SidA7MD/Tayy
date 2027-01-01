//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'name.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Name {
  /// Returns a new [Name] instance.
  Name({required this.ar, required this.fr});

  @JsonKey(name: r'ar', required: true, includeIfNull: false)
  final String ar;

  @JsonKey(name: r'fr', required: true, includeIfNull: false)
  final String fr;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Name && other.ar == ar && other.fr == fr;

  @override
  int get hashCode => ar.hashCode + fr.hashCode;

  factory Name.fromJson(Map<String, dynamic> json) => _$NameFromJson(json);

  Map<String, dynamic> toJson() => _$NameToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
