//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/name.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'zone.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Zone {
  /// Returns a new [Zone] instance.
  Zone({
    required this.id,

    required this.code,

    required this.name,

    required this.isOpen,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final Name name;

  @JsonKey(name: r'isOpen', required: true, includeIfNull: false)
  final bool isOpen;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Zone &&
          other.id == id &&
          other.code == code &&
          other.name == name &&
          other.isOpen == isOpen;

  @override
  int get hashCode =>
      id.hashCode + code.hashCode + name.hashCode + isOpen.hashCode;

  factory Zone.fromJson(Map<String, dynamic> json) => _$ZoneFromJson(json);

  Map<String, dynamic> toJson() => _$ZoneToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
