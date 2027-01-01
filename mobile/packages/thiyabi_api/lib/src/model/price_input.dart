//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/price_row.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'price_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PriceInput {
  /// Returns a new [PriceInput] instance.
  PriceInput({required this.effectiveFrom, this.note, required this.prices});

  @JsonKey(name: r'effectiveFrom', required: true, includeIfNull: false)
  final DateTime effectiveFrom;

  @JsonKey(name: r'note', required: false, includeIfNull: false)
  final String? note;

  @JsonKey(name: r'prices', required: true, includeIfNull: false)
  final List<PriceRow> prices;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PriceInput &&
          other.effectiveFrom == effectiveFrom &&
          other.note == note &&
          other.prices == prices;

  @override
  int get hashCode =>
      effectiveFrom.hashCode +
      (note == null ? 0 : note.hashCode) +
      prices.hashCode;

  factory PriceInput.fromJson(Map<String, dynamic> json) =>
      _$PriceInputFromJson(json);

  Map<String, dynamic> toJson() => _$PriceInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
