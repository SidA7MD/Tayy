// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'driver_mission.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DriverMissionCWProxy {
  DriverMission orderCode(String orderCode);

  DriverMission type(DriverMissionTypeEnum type);

  DriverMission at(DateTime at);

  DriverMission cash(int cash);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `DriverMission(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// DriverMission(...).copyWith(id: 12, name: "My name")
  /// ```
  DriverMission call({
    String orderCode,
    DriverMissionTypeEnum type,
    DateTime at,
    int cash,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfDriverMission.copyWith(...)` or call `instanceOfDriverMission.copyWith.fieldName(value)` for a single field.
class _$DriverMissionCWProxyImpl implements _$DriverMissionCWProxy {
  const _$DriverMissionCWProxyImpl(this._value);

  final DriverMission _value;

  @override
  DriverMission orderCode(String orderCode) => call(orderCode: orderCode);

  @override
  DriverMission type(DriverMissionTypeEnum type) => call(type: type);

  @override
  DriverMission at(DateTime at) => call(at: at);

  @override
  DriverMission cash(int cash) => call(cash: cash);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `DriverMission(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// DriverMission(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  DriverMission call({
    Object? orderCode = const $CopyWithPlaceholder(),
    Object? type = const $CopyWithPlaceholder(),
    Object? at = const $CopyWithPlaceholder(),
    Object? cash = const $CopyWithPlaceholder(),
  }) {
    return DriverMission(
      orderCode: orderCode == const $CopyWithPlaceholder() || orderCode == null
          ? _value.orderCode
          // ignore: cast_nullable_to_non_nullable
          : orderCode as String,
      type: type == const $CopyWithPlaceholder() || type == null
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as DriverMissionTypeEnum,
      at: at == const $CopyWithPlaceholder() || at == null
          ? _value.at
          // ignore: cast_nullable_to_non_nullable
          : at as DateTime,
      cash: cash == const $CopyWithPlaceholder() || cash == null
          ? _value.cash
          // ignore: cast_nullable_to_non_nullable
          : cash as int,
    );
  }
}

extension $DriverMissionCopyWith on DriverMission {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfDriverMission.copyWith(...)` or `instanceOfDriverMission.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DriverMissionCWProxy get copyWith => _$DriverMissionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DriverMission _$DriverMissionFromJson(Map<String, dynamic> json) =>
    $checkedCreate('DriverMission', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['orderCode', 'type', 'at', 'cash']);
      final val = DriverMission(
        orderCode: $checkedConvert('orderCode', (v) => v as String),
        type: $checkedConvert(
          'type',
          (v) => $enumDecode(
            _$DriverMissionTypeEnumEnumMap,
            v,
            unknownValue: DriverMissionTypeEnum.unknownDefaultOpenApi,
          ),
        ),
        at: $checkedConvert('at', (v) => DateTime.parse(v as String)),
        cash: $checkedConvert('cash', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$DriverMissionToJson(DriverMission instance) =>
    <String, dynamic>{
      'orderCode': instance.orderCode,
      'type': _$DriverMissionTypeEnumEnumMap[instance.type]!,
      'at': instance.at.toIso8601String(),
      'cash': instance.cash,
    };

const _$DriverMissionTypeEnumEnumMap = {
  DriverMissionTypeEnum.pickup: 'pickup',
  DriverMissionTypeEnum.delivery: 'delivery',
  DriverMissionTypeEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
