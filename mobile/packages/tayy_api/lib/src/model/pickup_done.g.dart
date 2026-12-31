// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pickup_done.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PickupDoneCWProxy {
  PickupDone bagLetters(List<String> bagLetters);

  PickupDone code(String? code);

  PickupDone codeMissingReason(
    PickupDoneCodeMissingReasonEnum? codeMissingReason,
  );

  PickupDone occurredAt(DateTime occurredAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PickupDone(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PickupDone(...).copyWith(id: 12, name: "My name")
  /// ```
  PickupDone call({
    List<String> bagLetters,
    String? code,
    PickupDoneCodeMissingReasonEnum? codeMissingReason,
    DateTime occurredAt,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPickupDone.copyWith(...)` or call `instanceOfPickupDone.copyWith.fieldName(value)` for a single field.
class _$PickupDoneCWProxyImpl implements _$PickupDoneCWProxy {
  const _$PickupDoneCWProxyImpl(this._value);

  final PickupDone _value;

  @override
  PickupDone bagLetters(List<String> bagLetters) =>
      call(bagLetters: bagLetters);

  @override
  PickupDone code(String? code) => call(code: code);

  @override
  PickupDone codeMissingReason(
    PickupDoneCodeMissingReasonEnum? codeMissingReason,
  ) => call(codeMissingReason: codeMissingReason);

  @override
  PickupDone occurredAt(DateTime occurredAt) => call(occurredAt: occurredAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PickupDone(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PickupDone(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PickupDone call({
    Object? bagLetters = const $CopyWithPlaceholder(),
    Object? code = const $CopyWithPlaceholder(),
    Object? codeMissingReason = const $CopyWithPlaceholder(),
    Object? occurredAt = const $CopyWithPlaceholder(),
  }) {
    return PickupDone(
      bagLetters:
          bagLetters == const $CopyWithPlaceholder() || bagLetters == null
          ? _value.bagLetters
          // ignore: cast_nullable_to_non_nullable
          : bagLetters as List<String>,
      code: code == const $CopyWithPlaceholder()
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String?,
      codeMissingReason: codeMissingReason == const $CopyWithPlaceholder()
          ? _value.codeMissingReason
          // ignore: cast_nullable_to_non_nullable
          : codeMissingReason as PickupDoneCodeMissingReasonEnum?,
      occurredAt:
          occurredAt == const $CopyWithPlaceholder() || occurredAt == null
          ? _value.occurredAt
          // ignore: cast_nullable_to_non_nullable
          : occurredAt as DateTime,
    );
  }
}

extension $PickupDoneCopyWith on PickupDone {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPickupDone.copyWith(...)` or `instanceOfPickupDone.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PickupDoneCWProxy get copyWith => _$PickupDoneCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PickupDone _$PickupDoneFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PickupDone', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['bagLetters', 'occurredAt']);
      final val = PickupDone(
        bagLetters: $checkedConvert(
          'bagLetters',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
        code: $checkedConvert('code', (v) => v as String?),
        codeMissingReason: $checkedConvert(
          'codeMissingReason',
          (v) => $enumDecodeNullable(
            _$PickupDoneCodeMissingReasonEnumEnumMap,
            v,
            unknownValue: PickupDoneCodeMissingReasonEnum.unknownDefaultOpenApi,
          ),
        ),
        occurredAt: $checkedConvert(
          'occurredAt',
          (v) => DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$PickupDoneToJson(PickupDone instance) =>
    <String, dynamic>{
      'bagLetters': instance.bagLetters,
      'code': ?instance.code,
      'codeMissingReason':
          ?_$PickupDoneCodeMissingReasonEnumEnumMap[instance.codeMissingReason],
      'occurredAt': instance.occurredAt.toIso8601String(),
    };

const _$PickupDoneCodeMissingReasonEnumEnumMap = {
  PickupDoneCodeMissingReasonEnum.noPhone: 'no_phone',
  PickupDoneCodeMissingReasonEnum.refused: 'refused',
  PickupDoneCodeMissingReasonEnum.other: 'other',
  PickupDoneCodeMissingReasonEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
