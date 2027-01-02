//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'evening_booking.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class EveningBooking {
  /// Returns a new [EveningBooking] instance.
  EveningBooking({required this.open});

  @JsonKey(name: r'open', required: true, includeIfNull: false)
  final bool open;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is EveningBooking && other.open == open;

  @override
  int get hashCode => open.hashCode;

  factory EveningBooking.fromJson(Map<String, dynamic> json) =>
      _$EveningBookingFromJson(json);

  Map<String, dynamic> toJson() => _$EveningBookingToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
