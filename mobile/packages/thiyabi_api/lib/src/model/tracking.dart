//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/tracked_driver.dart';
import 'package:thiyabi_api/src/model/point.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'tracking.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Tracking {
  /// Returns a new [Tracking] instance.
  Tracking({
    required this.status,

    required this.stage,

    required this.etaMinutes,

    required this.driver,

    required this.position,

    required this.positionAt,

    required this.destination,

    required this.route,

    required this.refreshSeconds,
  });

  @JsonKey(
    name: r'status',
    required: true,
    includeIfNull: false,
    unknownEnumValue: TrackingStatusEnum.unknownDefaultOpenApi,
  )
  final TrackingStatusEnum status;

  @JsonKey(
    name: r'stage',
    required: true,
    includeIfNull: false,
    unknownEnumValue: TrackingStageEnum.unknownDefaultOpenApi,
  )
  final TrackingStageEnum stage;

  @JsonKey(name: r'etaMinutes', required: true, includeIfNull: true)
  final int? etaMinutes;

  @JsonKey(name: r'driver', required: true, includeIfNull: true)
  final TrackedDriver? driver;

  @JsonKey(name: r'position', required: true, includeIfNull: true)
  final Point? position;

  @JsonKey(name: r'positionAt', required: true, includeIfNull: true)
  final DateTime? positionAt;

  @JsonKey(name: r'destination', required: true, includeIfNull: false)
  final Point destination;

  /// Encoded polyline, when a route is known.
  @JsonKey(name: r'route', required: true, includeIfNull: true)
  final String? route;

  @JsonKey(name: r'refreshSeconds', required: true, includeIfNull: false)
  final int refreshSeconds;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Tracking &&
          other.status == status &&
          other.stage == stage &&
          other.etaMinutes == etaMinutes &&
          other.driver == driver &&
          other.position == position &&
          other.positionAt == positionAt &&
          other.destination == destination &&
          other.route == route &&
          other.refreshSeconds == refreshSeconds;

  @override
  int get hashCode =>
      status.hashCode +
      stage.hashCode +
      (etaMinutes == null ? 0 : etaMinutes.hashCode) +
      (driver == null ? 0 : driver.hashCode) +
      (position == null ? 0 : position.hashCode) +
      (positionAt == null ? 0 : positionAt.hashCode) +
      destination.hashCode +
      (route == null ? 0 : route.hashCode) +
      refreshSeconds.hashCode;

  factory Tracking.fromJson(Map<String, dynamic> json) =>
      _$TrackingFromJson(json);

  Map<String, dynamic> toJson() => _$TrackingToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum TrackingStatusEnum {
  @JsonValue(r'placed')
  placed(r'placed'),
  @JsonValue(r'dispatched')
  dispatched(r'dispatched'),
  @JsonValue(r'pickup_en_route')
  pickupEnRoute(r'pickup_en_route'),
  @JsonValue(r'picked_up')
  pickedUp(r'picked_up'),
  @JsonValue(r'at_laundry')
  atLaundry(r'at_laundry'),
  @JsonValue(r'washing')
  washing(r'washing'),
  @JsonValue(r'ready')
  ready(r'ready'),
  @JsonValue(r'out_for_delivery')
  outForDelivery(r'out_for_delivery'),
  @JsonValue(r'delivered')
  delivered(r'delivered'),
  @JsonValue(r'cancelled')
  cancelled(r'cancelled'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const TrackingStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum TrackingStageEnum {
  @JsonValue(r'waiting')
  waiting(r'waiting'),
  @JsonValue(r'on_the_way')
  onTheWay(r'on_the_way'),
  @JsonValue(r'arrived')
  arrived(r'arrived'),
  @JsonValue(r'finished')
  finished(r'finished'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const TrackingStageEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
