//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'slot_template.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SlotTemplate {
  /// Returns a new [SlotTemplate] instance.
  SlotTemplate({
    required this.id,

    required this.weekday,

    required this.from,

    required this.to,

    required this.capacity,

    required this.cutoffMinutes,

    required this.returnDays,

    required this.returnBy,

    required this.laundryReadyBy,

    required this.isActive,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  /// 0 is Sunday.
  @JsonKey(name: r'weekday', required: true, includeIfNull: false)
  final int weekday;

  @JsonKey(name: r'from', required: true, includeIfNull: false)
  final String from;

  @JsonKey(name: r'to', required: true, includeIfNull: false)
  final String to;

  @JsonKey(name: r'capacity', required: true, includeIfNull: false)
  final int capacity;

  @JsonKey(name: r'cutoffMinutes', required: true, includeIfNull: false)
  final int cutoffMinutes;

  @JsonKey(name: r'returnDays', required: true, includeIfNull: false)
  final int returnDays;

  @JsonKey(name: r'returnBy', required: true, includeIfNull: false)
  final String returnBy;

  @JsonKey(name: r'laundryReadyBy', required: true, includeIfNull: false)
  final String laundryReadyBy;

  @JsonKey(name: r'isActive', required: true, includeIfNull: false)
  final bool isActive;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SlotTemplate &&
          other.id == id &&
          other.weekday == weekday &&
          other.from == from &&
          other.to == to &&
          other.capacity == capacity &&
          other.cutoffMinutes == cutoffMinutes &&
          other.returnDays == returnDays &&
          other.returnBy == returnBy &&
          other.laundryReadyBy == laundryReadyBy &&
          other.isActive == isActive;

  @override
  int get hashCode =>
      id.hashCode +
      weekday.hashCode +
      from.hashCode +
      to.hashCode +
      capacity.hashCode +
      cutoffMinutes.hashCode +
      returnDays.hashCode +
      returnBy.hashCode +
      laundryReadyBy.hashCode +
      isActive.hashCode;

  factory SlotTemplate.fromJson(Map<String, dynamic> json) =>
      _$SlotTemplateFromJson(json);

  Map<String, dynamic> toJson() => _$SlotTemplateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
