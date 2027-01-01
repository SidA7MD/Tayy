// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'round_order.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RoundOrderCWProxy {
  RoundOrder stopIds(List<String> stopIds);

  RoundOrder version(int version);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `RoundOrder(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// RoundOrder(...).copyWith(id: 12, name: "My name")
  /// ```
  RoundOrder call({List<String> stopIds, int version});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfRoundOrder.copyWith(...)` or call `instanceOfRoundOrder.copyWith.fieldName(value)` for a single field.
class _$RoundOrderCWProxyImpl implements _$RoundOrderCWProxy {
  const _$RoundOrderCWProxyImpl(this._value);

  final RoundOrder _value;

  @override
  RoundOrder stopIds(List<String> stopIds) => call(stopIds: stopIds);

  @override
  RoundOrder version(int version) => call(version: version);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `RoundOrder(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// RoundOrder(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  RoundOrder call({
    Object? stopIds = const $CopyWithPlaceholder(),
    Object? version = const $CopyWithPlaceholder(),
  }) {
    return RoundOrder(
      stopIds: stopIds == const $CopyWithPlaceholder() || stopIds == null
          ? _value.stopIds
          // ignore: cast_nullable_to_non_nullable
          : stopIds as List<String>,
      version: version == const $CopyWithPlaceholder() || version == null
          ? _value.version
          // ignore: cast_nullable_to_non_nullable
          : version as int,
    );
  }
}

extension $RoundOrderCopyWith on RoundOrder {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfRoundOrder.copyWith(...)` or `instanceOfRoundOrder.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RoundOrderCWProxy get copyWith => _$RoundOrderCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RoundOrder _$RoundOrderFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RoundOrder', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['stopIds', 'version']);
      final val = RoundOrder(
        stopIds: $checkedConvert(
          'stopIds',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
        version: $checkedConvert('version', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$RoundOrderToJson(RoundOrder instance) =>
    <String, dynamic>{'stopIds': instance.stopIds, 'version': instance.version};
