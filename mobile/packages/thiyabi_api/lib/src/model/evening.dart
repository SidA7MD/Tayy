//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/booking_state.dart';
import 'package:thiyabi_api/src/model/evening_count.dart';
import 'package:thiyabi_api/src/model/evening_laundry.dart';
import 'package:thiyabi_api/src/model/evening_driver.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'evening.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Evening {
  /// Returns a new [Evening] instance.
  Evening({
    required this.day,

    required this.planned,

    required this.booking,

    required this.closedByHand,

    required this.booked,

    required this.places,

    required this.toSend,

    required this.toCollect,

    required this.toDeliver,

    required this.readyBy,

    required this.warnAt,

    required this.laundries,

    required this.drivers,
  });

  @JsonKey(name: r'day', required: true, includeIfNull: false)
  final DateTime day;

  /// False until the plan of the evenings is saved.
  @JsonKey(name: r'planned', required: true, includeIfNull: false)
  final bool planned;

  @JsonKey(name: r'booking', required: true, includeIfNull: false)
  final BookingState booking;

  /// Closed before its hour, and can be opened again.
  @JsonKey(name: r'closedByHand', required: true, includeIfNull: false)
  final bool closedByHand;

  @JsonKey(name: r'booked', required: true, includeIfNull: false)
  final int booked;

  @JsonKey(name: r'places', required: true, includeIfNull: false)
  final int places;

  @JsonKey(name: r'toSend', required: true, includeIfNull: false)
  final int toSend;

  @JsonKey(name: r'toCollect', required: true, includeIfNull: false)
  final EveningCount toCollect;

  @JsonKey(name: r'toDeliver', required: true, includeIfNull: false)
  final EveningCount toDeliver;

  @JsonKey(name: r'readyBy', required: true, includeIfNull: true)
  final DateTime? readyBy;

  @JsonKey(name: r'warnAt', required: true, includeIfNull: true)
  final DateTime? warnAt;

  @JsonKey(name: r'laundries', required: true, includeIfNull: false)
  final List<EveningLaundry> laundries;

  @JsonKey(name: r'drivers', required: true, includeIfNull: false)
  final List<EveningDriver> drivers;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Evening &&
          other.day == day &&
          other.planned == planned &&
          other.booking == booking &&
          other.closedByHand == closedByHand &&
          other.booked == booked &&
          other.places == places &&
          other.toSend == toSend &&
          other.toCollect == toCollect &&
          other.toDeliver == toDeliver &&
          other.readyBy == readyBy &&
          other.warnAt == warnAt &&
          other.laundries == laundries &&
          other.drivers == drivers;

  @override
  int get hashCode =>
      day.hashCode +
      planned.hashCode +
      booking.hashCode +
      closedByHand.hashCode +
      booked.hashCode +
      places.hashCode +
      toSend.hashCode +
      toCollect.hashCode +
      toDeliver.hashCode +
      (readyBy == null ? 0 : readyBy.hashCode) +
      (warnAt == null ? 0 : warnAt.hashCode) +
      laundries.hashCode +
      drivers.hashCode;

  factory Evening.fromJson(Map<String, dynamic> json) =>
      _$EveningFromJson(json);

  Map<String, dynamic> toJson() => _$EveningToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
