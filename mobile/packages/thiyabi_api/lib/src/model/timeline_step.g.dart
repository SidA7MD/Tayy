// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'timeline_step.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$TimelineStepCWProxy {
  TimelineStep step(TimelineStepStepEnum step);

  TimelineStep state(TimelineStepStateEnum state);

  TimelineStep at(DateTime? at);

  TimelineStep expectedBy(DateTime? expectedBy);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `TimelineStep(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// TimelineStep(...).copyWith(id: 12, name: "My name")
  /// ```
  TimelineStep call({
    TimelineStepStepEnum step,
    TimelineStepStateEnum state,
    DateTime? at,
    DateTime? expectedBy,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfTimelineStep.copyWith(...)` or call `instanceOfTimelineStep.copyWith.fieldName(value)` for a single field.
class _$TimelineStepCWProxyImpl implements _$TimelineStepCWProxy {
  const _$TimelineStepCWProxyImpl(this._value);

  final TimelineStep _value;

  @override
  TimelineStep step(TimelineStepStepEnum step) => call(step: step);

  @override
  TimelineStep state(TimelineStepStateEnum state) => call(state: state);

  @override
  TimelineStep at(DateTime? at) => call(at: at);

  @override
  TimelineStep expectedBy(DateTime? expectedBy) => call(expectedBy: expectedBy);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `TimelineStep(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// TimelineStep(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  TimelineStep call({
    Object? step = const $CopyWithPlaceholder(),
    Object? state = const $CopyWithPlaceholder(),
    Object? at = const $CopyWithPlaceholder(),
    Object? expectedBy = const $CopyWithPlaceholder(),
  }) {
    return TimelineStep(
      step: step == const $CopyWithPlaceholder() || step == null
          ? _value.step
          // ignore: cast_nullable_to_non_nullable
          : step as TimelineStepStepEnum,
      state: state == const $CopyWithPlaceholder() || state == null
          ? _value.state
          // ignore: cast_nullable_to_non_nullable
          : state as TimelineStepStateEnum,
      at: at == const $CopyWithPlaceholder()
          ? _value.at
          // ignore: cast_nullable_to_non_nullable
          : at as DateTime?,
      expectedBy: expectedBy == const $CopyWithPlaceholder()
          ? _value.expectedBy
          // ignore: cast_nullable_to_non_nullable
          : expectedBy as DateTime?,
    );
  }
}

extension $TimelineStepCopyWith on TimelineStep {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfTimelineStep.copyWith(...)` or `instanceOfTimelineStep.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$TimelineStepCWProxy get copyWith => _$TimelineStepCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TimelineStep _$TimelineStepFromJson(Map<String, dynamic> json) =>
    $checkedCreate('TimelineStep', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['step', 'state', 'at', 'expectedBy'],
      );
      final val = TimelineStep(
        step: $checkedConvert(
          'step',
          (v) => $enumDecode(
            _$TimelineStepStepEnumEnumMap,
            v,
            unknownValue: TimelineStepStepEnum.unknownDefaultOpenApi,
          ),
        ),
        state: $checkedConvert(
          'state',
          (v) => $enumDecode(
            _$TimelineStepStateEnumEnumMap,
            v,
            unknownValue: TimelineStepStateEnum.unknownDefaultOpenApi,
          ),
        ),
        at: $checkedConvert(
          'at',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        expectedBy: $checkedConvert(
          'expectedBy',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$TimelineStepToJson(TimelineStep instance) =>
    <String, dynamic>{
      'step': _$TimelineStepStepEnumEnumMap[instance.step]!,
      'state': _$TimelineStepStateEnumEnumMap[instance.state]!,
      'at': instance.at?.toIso8601String(),
      'expectedBy': instance.expectedBy?.toIso8601String(),
    };

const _$TimelineStepStepEnumEnumMap = {
  TimelineStepStepEnum.pickedUp: 'picked_up',
  TimelineStepStepEnum.counted: 'counted',
  TimelineStepStepEnum.washing: 'washing',
  TimelineStepStepEnum.ready: 'ready',
  TimelineStepStepEnum.delivered: 'delivered',
  TimelineStepStepEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$TimelineStepStateEnumEnumMap = {
  TimelineStepStateEnum.done: 'done',
  TimelineStepStateEnum.current: 'current',
  TimelineStepStateEnum.next: 'next',
  TimelineStepStateEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
