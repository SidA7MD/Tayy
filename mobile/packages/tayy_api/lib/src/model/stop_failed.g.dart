// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stop_failed.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$StopFailedCWProxy {
  StopFailed reason(StopFailedReasonEnum reason);

  StopFailed note(String? note);

  StopFailed fileIds(List<String>? fileIds);

  StopFailed occurredAt(DateTime occurredAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `StopFailed(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// StopFailed(...).copyWith(id: 12, name: "My name")
  /// ```
  StopFailed call({
    StopFailedReasonEnum reason,
    String? note,
    List<String>? fileIds,
    DateTime occurredAt,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfStopFailed.copyWith(...)` or call `instanceOfStopFailed.copyWith.fieldName(value)` for a single field.
class _$StopFailedCWProxyImpl implements _$StopFailedCWProxy {
  const _$StopFailedCWProxyImpl(this._value);

  final StopFailed _value;

  @override
  StopFailed reason(StopFailedReasonEnum reason) => call(reason: reason);

  @override
  StopFailed note(String? note) => call(note: note);

  @override
  StopFailed fileIds(List<String>? fileIds) => call(fileIds: fileIds);

  @override
  StopFailed occurredAt(DateTime occurredAt) => call(occurredAt: occurredAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `StopFailed(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// StopFailed(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  StopFailed call({
    Object? reason = const $CopyWithPlaceholder(),
    Object? note = const $CopyWithPlaceholder(),
    Object? fileIds = const $CopyWithPlaceholder(),
    Object? occurredAt = const $CopyWithPlaceholder(),
  }) {
    return StopFailed(
      reason: reason == const $CopyWithPlaceholder() || reason == null
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as StopFailedReasonEnum,
      note: note == const $CopyWithPlaceholder()
          ? _value.note
          // ignore: cast_nullable_to_non_nullable
          : note as String?,
      fileIds: fileIds == const $CopyWithPlaceholder()
          ? _value.fileIds
          // ignore: cast_nullable_to_non_nullable
          : fileIds as List<String>?,
      occurredAt:
          occurredAt == const $CopyWithPlaceholder() || occurredAt == null
          ? _value.occurredAt
          // ignore: cast_nullable_to_non_nullable
          : occurredAt as DateTime,
    );
  }
}

extension $StopFailedCopyWith on StopFailed {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfStopFailed.copyWith(...)` or `instanceOfStopFailed.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$StopFailedCWProxy get copyWith => _$StopFailedCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StopFailed _$StopFailedFromJson(Map<String, dynamic> json) =>
    $checkedCreate('StopFailed', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['reason', 'occurredAt']);
      final val = StopFailed(
        reason: $checkedConvert(
          'reason',
          (v) => $enumDecode(
            _$StopFailedReasonEnumEnumMap,
            v,
            unknownValue: StopFailedReasonEnum.unknownDefaultOpenApi,
          ),
        ),
        note: $checkedConvert('note', (v) => v as String?),
        fileIds: $checkedConvert(
          'fileIds',
          (v) => (v as List<dynamic>?)?.map((e) => e as String).toList(),
        ),
        occurredAt: $checkedConvert(
          'occurredAt',
          (v) => DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$StopFailedToJson(StopFailed instance) =>
    <String, dynamic>{
      'reason': _$StopFailedReasonEnumEnumMap[instance.reason]!,
      'note': ?instance.note,
      'fileIds': ?instance.fileIds,
      'occurredAt': instance.occurredAt.toIso8601String(),
    };

const _$StopFailedReasonEnumEnumMap = {
  StopFailedReasonEnum.noAnswer: 'no_answer',
  StopFailedReasonEnum.absent: 'absent',
  StopFailedReasonEnum.refused: 'refused',
  StopFailedReasonEnum.wrongAddress: 'wrong_address',
  StopFailedReasonEnum.laundryClosed: 'laundry_closed',
  StopFailedReasonEnum.bagMismatch: 'bag_mismatch',
  StopFailedReasonEnum.vehicle: 'vehicle',
  StopFailedReasonEnum.other: 'other',
  StopFailedReasonEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
