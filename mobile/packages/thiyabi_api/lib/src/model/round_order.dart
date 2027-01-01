//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'round_order.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RoundOrder {
  /// Returns a new [RoundOrder] instance.
  RoundOrder({required this.stopIds, required this.version});

  @JsonKey(name: r'stopIds', required: true, includeIfNull: false)
  final List<String> stopIds;

  /// From the round you edited; refused if it changed.
  @JsonKey(name: r'version', required: true, includeIfNull: false)
  final int version;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RoundOrder &&
          other.stopIds == stopIds &&
          other.version == version;

  @override
  int get hashCode => stopIds.hashCode + version.hashCode;

  factory RoundOrder.fromJson(Map<String, dynamic> json) =>
      _$RoundOrderFromJson(json);

  Map<String, dynamic> toJson() => _$RoundOrderToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
