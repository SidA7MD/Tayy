//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'not_ready.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class NotReady {
  /// Returns a new [NotReady] instance.
  NotReady({
    required this.laundry,

    required this.orderCode,

    required this.bags,
  });

  @JsonKey(name: r'laundry', required: true, includeIfNull: false)
  final String laundry;

  @JsonKey(name: r'orderCode', required: true, includeIfNull: false)
  final String orderCode;

  @JsonKey(name: r'bags', required: true, includeIfNull: false)
  final int bags;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NotReady &&
          other.laundry == laundry &&
          other.orderCode == orderCode &&
          other.bags == bags;

  @override
  int get hashCode => laundry.hashCode + orderCode.hashCode + bags.hashCode;

  factory NotReady.fromJson(Map<String, dynamic> json) =>
      _$NotReadyFromJson(json);

  Map<String, dynamic> toJson() => _$NotReadyToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
