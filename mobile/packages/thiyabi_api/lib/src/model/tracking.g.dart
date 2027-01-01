// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tracking.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$TrackingCWProxy {
  Tracking status(TrackingStatusEnum status);

  Tracking stage(TrackingStageEnum stage);

  Tracking etaMinutes(int? etaMinutes);

  Tracking driver(TrackedDriver? driver);

  Tracking position(Point? position);

  Tracking positionAt(DateTime? positionAt);

  Tracking destination(Point destination);

  Tracking route(String? route);

  Tracking refreshSeconds(int refreshSeconds);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Tracking(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Tracking(...).copyWith(id: 12, name: "My name")
  /// ```
  Tracking call({
    TrackingStatusEnum status,
    TrackingStageEnum stage,
    int? etaMinutes,
    TrackedDriver? driver,
    Point? position,
    DateTime? positionAt,
    Point destination,
    String? route,
    int refreshSeconds,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfTracking.copyWith(...)` or call `instanceOfTracking.copyWith.fieldName(value)` for a single field.
class _$TrackingCWProxyImpl implements _$TrackingCWProxy {
  const _$TrackingCWProxyImpl(this._value);

  final Tracking _value;

  @override
  Tracking status(TrackingStatusEnum status) => call(status: status);

  @override
  Tracking stage(TrackingStageEnum stage) => call(stage: stage);

  @override
  Tracking etaMinutes(int? etaMinutes) => call(etaMinutes: etaMinutes);

  @override
  Tracking driver(TrackedDriver? driver) => call(driver: driver);

  @override
  Tracking position(Point? position) => call(position: position);

  @override
  Tracking positionAt(DateTime? positionAt) => call(positionAt: positionAt);

  @override
  Tracking destination(Point destination) => call(destination: destination);

  @override
  Tracking route(String? route) => call(route: route);

  @override
  Tracking refreshSeconds(int refreshSeconds) =>
      call(refreshSeconds: refreshSeconds);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Tracking(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Tracking(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  Tracking call({
    Object? status = const $CopyWithPlaceholder(),
    Object? stage = const $CopyWithPlaceholder(),
    Object? etaMinutes = const $CopyWithPlaceholder(),
    Object? driver = const $CopyWithPlaceholder(),
    Object? position = const $CopyWithPlaceholder(),
    Object? positionAt = const $CopyWithPlaceholder(),
    Object? destination = const $CopyWithPlaceholder(),
    Object? route = const $CopyWithPlaceholder(),
    Object? refreshSeconds = const $CopyWithPlaceholder(),
  }) {
    return Tracking(
      status: status == const $CopyWithPlaceholder() || status == null
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as TrackingStatusEnum,
      stage: stage == const $CopyWithPlaceholder() || stage == null
          ? _value.stage
          // ignore: cast_nullable_to_non_nullable
          : stage as TrackingStageEnum,
      etaMinutes: etaMinutes == const $CopyWithPlaceholder()
          ? _value.etaMinutes
          // ignore: cast_nullable_to_non_nullable
          : etaMinutes as int?,
      driver: driver == const $CopyWithPlaceholder()
          ? _value.driver
          // ignore: cast_nullable_to_non_nullable
          : driver as TrackedDriver?,
      position: position == const $CopyWithPlaceholder()
          ? _value.position
          // ignore: cast_nullable_to_non_nullable
          : position as Point?,
      positionAt: positionAt == const $CopyWithPlaceholder()
          ? _value.positionAt
          // ignore: cast_nullable_to_non_nullable
          : positionAt as DateTime?,
      destination:
          destination == const $CopyWithPlaceholder() || destination == null
          ? _value.destination
          // ignore: cast_nullable_to_non_nullable
          : destination as Point,
      route: route == const $CopyWithPlaceholder()
          ? _value.route
          // ignore: cast_nullable_to_non_nullable
          : route as String?,
      refreshSeconds:
          refreshSeconds == const $CopyWithPlaceholder() ||
              refreshSeconds == null
          ? _value.refreshSeconds
          // ignore: cast_nullable_to_non_nullable
          : refreshSeconds as int,
    );
  }
}

extension $TrackingCopyWith on Tracking {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfTracking.copyWith(...)` or `instanceOfTracking.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$TrackingCWProxy get copyWith => _$TrackingCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Tracking _$TrackingFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Tracking', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'status',
          'stage',
          'etaMinutes',
          'driver',
          'position',
          'positionAt',
          'destination',
          'route',
          'refreshSeconds',
        ],
      );
      final val = Tracking(
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(
            _$TrackingStatusEnumEnumMap,
            v,
            unknownValue: TrackingStatusEnum.unknownDefaultOpenApi,
          ),
        ),
        stage: $checkedConvert(
          'stage',
          (v) => $enumDecode(
            _$TrackingStageEnumEnumMap,
            v,
            unknownValue: TrackingStageEnum.unknownDefaultOpenApi,
          ),
        ),
        etaMinutes: $checkedConvert('etaMinutes', (v) => (v as num?)?.toInt()),
        driver: $checkedConvert(
          'driver',
          (v) => v == null
              ? null
              : TrackedDriver.fromJson(v as Map<String, dynamic>),
        ),
        position: $checkedConvert(
          'position',
          (v) => v == null ? null : Point.fromJson(v as Map<String, dynamic>),
        ),
        positionAt: $checkedConvert(
          'positionAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        destination: $checkedConvert(
          'destination',
          (v) => Point.fromJson(v as Map<String, dynamic>),
        ),
        route: $checkedConvert('route', (v) => v as String?),
        refreshSeconds: $checkedConvert(
          'refreshSeconds',
          (v) => (v as num).toInt(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$TrackingToJson(Tracking instance) => <String, dynamic>{
  'status': _$TrackingStatusEnumEnumMap[instance.status]!,
  'stage': _$TrackingStageEnumEnumMap[instance.stage]!,
  'etaMinutes': instance.etaMinutes,
  'driver': instance.driver?.toJson(),
  'position': instance.position?.toJson(),
  'positionAt': instance.positionAt?.toIso8601String(),
  'destination': instance.destination.toJson(),
  'route': instance.route,
  'refreshSeconds': instance.refreshSeconds,
};

const _$TrackingStatusEnumEnumMap = {
  TrackingStatusEnum.placed: 'placed',
  TrackingStatusEnum.dispatched: 'dispatched',
  TrackingStatusEnum.pickupEnRoute: 'pickup_en_route',
  TrackingStatusEnum.pickedUp: 'picked_up',
  TrackingStatusEnum.atLaundry: 'at_laundry',
  TrackingStatusEnum.washing: 'washing',
  TrackingStatusEnum.ready: 'ready',
  TrackingStatusEnum.outForDelivery: 'out_for_delivery',
  TrackingStatusEnum.delivered: 'delivered',
  TrackingStatusEnum.cancelled: 'cancelled',
  TrackingStatusEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$TrackingStageEnumEnumMap = {
  TrackingStageEnum.waiting: 'waiting',
  TrackingStageEnum.onTheWay: 'on_the_way',
  TrackingStageEnum.arrived: 'arrived',
  TrackingStageEnum.finished: 'finished',
  TrackingStageEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
