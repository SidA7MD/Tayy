//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/name.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'category.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Category {
  /// Returns a new [Category] instance.
  Category({
    required this.id,

    required this.code,

    required this.name,

    required this.icon,

    required this.price,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final Name name;

  @JsonKey(name: r'icon', required: true, includeIfNull: false)
  final String icon;

  /// Whole MRU for one piece, margin included.
  // minimum: 0
  @JsonKey(name: r'price', required: true, includeIfNull: false)
  final int price;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Category &&
          other.id == id &&
          other.code == code &&
          other.name == name &&
          other.icon == icon &&
          other.price == price;

  @override
  int get hashCode =>
      id.hashCode +
      code.hashCode +
      name.hashCode +
      icon.hashCode +
      price.hashCode;

  factory Category.fromJson(Map<String, dynamic> json) =>
      _$CategoryFromJson(json);

  Map<String, dynamic> toJson() => _$CategoryToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
