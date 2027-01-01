//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/slot.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'slot_day.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SlotDay {
  /// Returns a new [SlotDay] instance.
  SlotDay({required this.day, required this.slots});

  @JsonKey(name: r'day', required: true, includeIfNull: false)
  final DateTime day;

  @JsonKey(name: r'slots', required: true, includeIfNull: false)
  final List<Slot> slots;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SlotDay && other.day == day && other.slots == slots;

  @override
  int get hashCode => day.hashCode + slots.hashCode;

  factory SlotDay.fromJson(Map<String, dynamic> json) =>
      _$SlotDayFromJson(json);

  Map<String, dynamic> toJson() => _$SlotDayToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
