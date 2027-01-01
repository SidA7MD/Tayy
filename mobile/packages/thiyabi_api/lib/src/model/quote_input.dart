//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/item_input.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'quote_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class QuoteInput {
  /// Returns a new [QuoteInput] instance.
  QuoteInput({required this.items});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<ItemInput> items;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is QuoteInput && other.items == items;

  @override
  int get hashCode => items.hashCode;

  factory QuoteInput.fromJson(Map<String, dynamic> json) =>
      _$QuoteInputFromJson(json);

  Map<String, dynamic> toJson() => _$QuoteInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
