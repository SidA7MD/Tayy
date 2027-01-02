//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'evening_plan_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class EveningPlanInput {
  /// Returns a new [EveningPlanInput] instance.
  EveningPlanInput({
    required this.bookFrom,

    required this.bookUntil,

    required this.collectFrom,

    required this.collectUntil,

    required this.readyBy,

    required this.warnAt,

    required this.deliverFrom,

    required this.deliverUntil,

    required this.places,

    required this.minutesPerVisit,

    required this.weekdays,

    this.laundryId,

    this.driverId,

    required this.autoSend,
  });

  @JsonKey(name: r'bookFrom', required: true, includeIfNull: false)
  final String bookFrom;

  @JsonKey(name: r'bookUntil', required: true, includeIfNull: false)
  final String bookUntil;

  @JsonKey(name: r'collectFrom', required: true, includeIfNull: false)
  final String collectFrom;

  @JsonKey(name: r'collectUntil', required: true, includeIfNull: false)
  final String collectUntil;

  @JsonKey(name: r'readyBy', required: true, includeIfNull: false)
  final String readyBy;

  @JsonKey(name: r'warnAt', required: true, includeIfNull: false)
  final String warnAt;

  @JsonKey(name: r'deliverFrom', required: true, includeIfNull: false)
  final String deliverFrom;

  @JsonKey(name: r'deliverUntil', required: true, includeIfNull: false)
  final String deliverUntil;

  /// Orders an evening.
  @JsonKey(name: r'places', required: true, includeIfNull: false)
  final int places;

  @JsonKey(name: r'minutesPerVisit', required: true, includeIfNull: false)
  final int minutesPerVisit;

  /// Days with a pickup, 0 is Sunday. The clothes go back the day after.
  @JsonKey(name: r'weekdays', required: true, includeIfNull: false)
  final List<int> weekdays;

  /// The main laundry. Null chooses the one with the most room.
  @JsonKey(name: r'laundryId', required: false, includeIfNull: false)
  final String? laundryId;

  @JsonKey(name: r'driverId', required: false, includeIfNull: false)
  final String? driverId;

  /// When booking closes, the orders go to the laundry by themselves.
  @JsonKey(name: r'autoSend', required: true, includeIfNull: false)
  final bool autoSend;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EveningPlanInput &&
          other.bookFrom == bookFrom &&
          other.bookUntil == bookUntil &&
          other.collectFrom == collectFrom &&
          other.collectUntil == collectUntil &&
          other.readyBy == readyBy &&
          other.warnAt == warnAt &&
          other.deliverFrom == deliverFrom &&
          other.deliverUntil == deliverUntil &&
          other.places == places &&
          other.minutesPerVisit == minutesPerVisit &&
          other.weekdays == weekdays &&
          other.laundryId == laundryId &&
          other.driverId == driverId &&
          other.autoSend == autoSend;

  @override
  int get hashCode =>
      bookFrom.hashCode +
      bookUntil.hashCode +
      collectFrom.hashCode +
      collectUntil.hashCode +
      readyBy.hashCode +
      warnAt.hashCode +
      deliverFrom.hashCode +
      deliverUntil.hashCode +
      places.hashCode +
      minutesPerVisit.hashCode +
      weekdays.hashCode +
      (laundryId == null ? 0 : laundryId.hashCode) +
      (driverId == null ? 0 : driverId.hashCode) +
      autoSend.hashCode;

  factory EveningPlanInput.fromJson(Map<String, dynamic> json) =>
      _$EveningPlanInputFromJson(json);

  Map<String, dynamic> toJson() => _$EveningPlanInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
