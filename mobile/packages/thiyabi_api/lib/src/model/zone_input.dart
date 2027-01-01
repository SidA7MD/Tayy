//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/name.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'zone_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ZoneInput {
  /// Returns a new [ZoneInput] instance.
  ZoneInput({
    required this.code,

    required this.name,

    required this.isOpen,

    this.area,
  });

  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final Name name;

  @JsonKey(name: r'isOpen', required: true, includeIfNull: false)
  final bool isOpen;

  /// GeoJSON MultiPolygon.
  @JsonKey(name: r'area', required: false, includeIfNull: false)
  final Map<String, Object>? area;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ZoneInput &&
          other.code == code &&
          other.name == name &&
          other.isOpen == isOpen &&
          other.area == area;

  @override
  int get hashCode =>
      code.hashCode + name.hashCode + isOpen.hashCode + area.hashCode;

  factory ZoneInput.fromJson(Map<String, dynamic> json) =>
      _$ZoneInputFromJson(json);

  Map<String, dynamic> toJson() => _$ZoneInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
