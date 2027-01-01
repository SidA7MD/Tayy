// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'handover.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$HandoverCWProxy {
  Handover id(String id);

  Handover driverName(String driverName);

  Handover expected(int expected);

  Handover declared(int declared);

  Handover counted(int? counted);

  Handover difference(int? difference);

  Handover status(HandoverStatusEnum status);

  Handover declaredAt(DateTime declaredAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Handover(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Handover(...).copyWith(id: 12, name: "My name")
  /// ```
  Handover call({
    String id,
    String driverName,
    int expected,
    int declared,
    int? counted,
    int? difference,
    HandoverStatusEnum status,
    DateTime declaredAt,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfHandover.copyWith(...)` or call `instanceOfHandover.copyWith.fieldName(value)` for a single field.
class _$HandoverCWProxyImpl implements _$HandoverCWProxy {
  const _$HandoverCWProxyImpl(this._value);

  final Handover _value;

  @override
  Handover id(String id) => call(id: id);

  @override
  Handover driverName(String driverName) => call(driverName: driverName);

  @override
  Handover expected(int expected) => call(expected: expected);

  @override
  Handover declared(int declared) => call(declared: declared);

  @override
  Handover counted(int? counted) => call(counted: counted);

  @override
  Handover difference(int? difference) => call(difference: difference);

  @override
  Handover status(HandoverStatusEnum status) => call(status: status);

  @override
  Handover declaredAt(DateTime declaredAt) => call(declaredAt: declaredAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Handover(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Handover(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  Handover call({
    Object? id = const $CopyWithPlaceholder(),
    Object? driverName = const $CopyWithPlaceholder(),
    Object? expected = const $CopyWithPlaceholder(),
    Object? declared = const $CopyWithPlaceholder(),
    Object? counted = const $CopyWithPlaceholder(),
    Object? difference = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? declaredAt = const $CopyWithPlaceholder(),
  }) {
    return Handover(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      driverName:
          driverName == const $CopyWithPlaceholder() || driverName == null
          ? _value.driverName
          // ignore: cast_nullable_to_non_nullable
          : driverName as String,
      expected: expected == const $CopyWithPlaceholder() || expected == null
          ? _value.expected
          // ignore: cast_nullable_to_non_nullable
          : expected as int,
      declared: declared == const $CopyWithPlaceholder() || declared == null
          ? _value.declared
          // ignore: cast_nullable_to_non_nullable
          : declared as int,
      counted: counted == const $CopyWithPlaceholder()
          ? _value.counted
          // ignore: cast_nullable_to_non_nullable
          : counted as int?,
      difference: difference == const $CopyWithPlaceholder()
          ? _value.difference
          // ignore: cast_nullable_to_non_nullable
          : difference as int?,
      status: status == const $CopyWithPlaceholder() || status == null
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as HandoverStatusEnum,
      declaredAt:
          declaredAt == const $CopyWithPlaceholder() || declaredAt == null
          ? _value.declaredAt
          // ignore: cast_nullable_to_non_nullable
          : declaredAt as DateTime,
    );
  }
}

extension $HandoverCopyWith on Handover {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfHandover.copyWith(...)` or `instanceOfHandover.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$HandoverCWProxy get copyWith => _$HandoverCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Handover _$HandoverFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Handover', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'driverName',
          'expected',
          'declared',
          'counted',
          'difference',
          'status',
          'declaredAt',
        ],
      );
      final val = Handover(
        id: $checkedConvert('id', (v) => v as String),
        driverName: $checkedConvert('driverName', (v) => v as String),
        expected: $checkedConvert('expected', (v) => (v as num).toInt()),
        declared: $checkedConvert('declared', (v) => (v as num).toInt()),
        counted: $checkedConvert('counted', (v) => (v as num?)?.toInt()),
        difference: $checkedConvert('difference', (v) => (v as num?)?.toInt()),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(
            _$HandoverStatusEnumEnumMap,
            v,
            unknownValue: HandoverStatusEnum.unknownDefaultOpenApi,
          ),
        ),
        declaredAt: $checkedConvert(
          'declaredAt',
          (v) => DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$HandoverToJson(Handover instance) => <String, dynamic>{
  'id': instance.id,
  'driverName': instance.driverName,
  'expected': instance.expected,
  'declared': instance.declared,
  'counted': instance.counted,
  'difference': instance.difference,
  'status': _$HandoverStatusEnumEnumMap[instance.status]!,
  'declaredAt': instance.declaredAt.toIso8601String(),
};

const _$HandoverStatusEnumEnumMap = {
  HandoverStatusEnum.declared: 'declared',
  HandoverStatusEnum.confirmed: 'confirmed',
  HandoverStatusEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
