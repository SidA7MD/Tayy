//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/name.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_category.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminCategory {
  /// Returns a new [AdminCategory] instance.
  AdminCategory({
    required this.id,

    required this.code,

    required this.name,

    required this.icon,

    required this.isActive,

    required this.customerPrice,

    required this.laundryPrice,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final Name name;

  @JsonKey(name: r'icon', required: true, includeIfNull: false)
  final String icon;

  @JsonKey(name: r'isActive', required: true, includeIfNull: false)
  final bool isActive;

  // minimum: 0
  @JsonKey(name: r'customerPrice', required: true, includeIfNull: false)
  final int customerPrice;

  // minimum: 0
  @JsonKey(name: r'laundryPrice', required: true, includeIfNull: false)
  final int laundryPrice;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminCategory &&
          other.id == id &&
          other.code == code &&
          other.name == name &&
          other.icon == icon &&
          other.isActive == isActive &&
          other.customerPrice == customerPrice &&
          other.laundryPrice == laundryPrice;

  @override
  int get hashCode =>
      id.hashCode +
      code.hashCode +
      name.hashCode +
      icon.hashCode +
      isActive.hashCode +
      customerPrice.hashCode +
      laundryPrice.hashCode;

  factory AdminCategory.fromJson(Map<String, dynamic> json) =>
      _$AdminCategoryFromJson(json);

  Map<String, dynamic> toJson() => _$AdminCategoryToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
