//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/name.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'laundry_category.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LaundryCategory {
  /// Returns a new [LaundryCategory] instance.
  LaundryCategory({
    required this.id,

    required this.name,

    required this.price,

    required this.quantity,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final Name name;

  // minimum: 0
  @JsonKey(name: r'price', required: true, includeIfNull: false)
  final int price;

  /// Pieces counted. Null before the count.
  @JsonKey(name: r'quantity', required: true, includeIfNull: true)
  final int? quantity;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LaundryCategory &&
          other.id == id &&
          other.name == name &&
          other.price == price &&
          other.quantity == quantity;

  @override
  int get hashCode =>
      id.hashCode +
      name.hashCode +
      price.hashCode +
      (quantity == null ? 0 : quantity.hashCode);

  factory LaundryCategory.fromJson(Map<String, dynamic> json) =>
      _$LaundryCategoryFromJson(json);

  Map<String, dynamic> toJson() => _$LaundryCategoryToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
