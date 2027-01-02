//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/stop_summary.dart';
import 'package:thiyabi_api/src/model/not_ready.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'round.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Round {
  /// Returns a new [Round] instance.
  Round({
    required this.day,

    required this.remaining,

    required this.done,

    required this.cashOnHand,

    required this.stops,

    required this.version,

    required this.notReady,

    required this.waitingOrders,

    required this.sentAt,
  });

  @JsonKey(name: r'day', required: true, includeIfNull: false)
  final DateTime day;

  @JsonKey(name: r'remaining', required: true, includeIfNull: false)
  final int remaining;

  @JsonKey(name: r'done', required: true, includeIfNull: false)
  final int done;

  // minimum: 0
  @JsonKey(name: r'cashOnHand', required: true, includeIfNull: false)
  final int cashOnHand;

  @JsonKey(name: r'stops', required: true, includeIfNull: false)
  final List<StopSummary> stops;

  /// Changes when dispatch reorders the round.
  @JsonKey(name: r'version', required: true, includeIfNull: false)
  final int version;

  @JsonKey(name: r'notReady', required: true, includeIfNull: false)
  final List<NotReady> notReady;

  /// Booked for today, and not sent to a driver yet.
  @JsonKey(name: r'waitingOrders', required: true, includeIfNull: false)
  final int waitingOrders;

  /// When they are sent by themselves. Null when dispatch sends them.
  @JsonKey(name: r'sentAt', required: true, includeIfNull: true)
  final DateTime? sentAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Round &&
          other.day == day &&
          other.remaining == remaining &&
          other.done == done &&
          other.cashOnHand == cashOnHand &&
          other.stops == stops &&
          other.version == version &&
          other.notReady == notReady &&
          other.waitingOrders == waitingOrders &&
          other.sentAt == sentAt;

  @override
  int get hashCode =>
      day.hashCode +
      remaining.hashCode +
      done.hashCode +
      cashOnHand.hashCode +
      stops.hashCode +
      version.hashCode +
      notReady.hashCode +
      waitingOrders.hashCode +
      (sentAt == null ? 0 : sentAt.hashCode);

  factory Round.fromJson(Map<String, dynamic> json) => _$RoundFromJson(json);

  Map<String, dynamic> toJson() => _$RoundToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
