//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/price_row.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'price_version.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PriceVersion {
  /// Returns a new [PriceVersion] instance.
  PriceVersion({
    required this.id,

    required this.effectiveFrom,

    required this.note,

    required this.prices,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'effectiveFrom', required: true, includeIfNull: false)
  final DateTime effectiveFrom;

  @JsonKey(name: r'note', required: true, includeIfNull: true)
  final String? note;

  @JsonKey(name: r'prices', required: true, includeIfNull: false)
  final List<PriceRow> prices;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PriceVersion &&
          other.id == id &&
          other.effectiveFrom == effectiveFrom &&
          other.note == note &&
          other.prices == prices;

  @override
  int get hashCode =>
      id.hashCode +
      effectiveFrom.hashCode +
      (note == null ? 0 : note.hashCode) +
      prices.hashCode;

  factory PriceVersion.fromJson(Map<String, dynamic> json) =>
      _$PriceVersionFromJson(json);

  Map<String, dynamic> toJson() => _$PriceVersionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
