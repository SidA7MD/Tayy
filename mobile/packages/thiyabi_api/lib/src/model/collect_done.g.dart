// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'collect_done.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CollectDoneCWProxy {
  CollectDone bagLetters(List<String> bagLetters);

  CollectDone code(String code);

  CollectDone occurredAt(DateTime occurredAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CollectDone(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CollectDone(...).copyWith(id: 12, name: "My name")
  /// ```
  CollectDone call({List<String> bagLetters, String code, DateTime occurredAt});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCollectDone.copyWith(...)` or call `instanceOfCollectDone.copyWith.fieldName(value)` for a single field.
class _$CollectDoneCWProxyImpl implements _$CollectDoneCWProxy {
  const _$CollectDoneCWProxyImpl(this._value);

  final CollectDone _value;

  @override
  CollectDone bagLetters(List<String> bagLetters) =>
      call(bagLetters: bagLetters);

  @override
  CollectDone code(String code) => call(code: code);

  @override
  CollectDone occurredAt(DateTime occurredAt) => call(occurredAt: occurredAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CollectDone(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CollectDone(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CollectDone call({
    Object? bagLetters = const $CopyWithPlaceholder(),
    Object? code = const $CopyWithPlaceholder(),
    Object? occurredAt = const $CopyWithPlaceholder(),
  }) {
    return CollectDone(
      bagLetters:
          bagLetters == const $CopyWithPlaceholder() || bagLetters == null
          ? _value.bagLetters
          // ignore: cast_nullable_to_non_nullable
          : bagLetters as List<String>,
      code: code == const $CopyWithPlaceholder() || code == null
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
      occurredAt:
          occurredAt == const $CopyWithPlaceholder() || occurredAt == null
          ? _value.occurredAt
          // ignore: cast_nullable_to_non_nullable
          : occurredAt as DateTime,
    );
  }
}

extension $CollectDoneCopyWith on CollectDone {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCollectDone.copyWith(...)` or `instanceOfCollectDone.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CollectDoneCWProxy get copyWith => _$CollectDoneCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CollectDone _$CollectDoneFromJson(Map<String, dynamic> json) => $checkedCreate(
  'CollectDone',
  json,
  ($checkedConvert) {
    $checkKeys(json, requiredKeys: const ['bagLetters', 'code', 'occurredAt']);
    final val = CollectDone(
      bagLetters: $checkedConvert(
        'bagLetters',
        (v) => (v as List<dynamic>).map((e) => e as String).toList(),
      ),
      code: $checkedConvert('code', (v) => v as String),
      occurredAt: $checkedConvert(
        'occurredAt',
        (v) => DateTime.parse(v as String),
      ),
    );
    return val;
  },
);

Map<String, dynamic> _$CollectDoneToJson(CollectDone instance) =>
    <String, dynamic>{
      'bagLetters': instance.bagLetters,
      'code': instance.code,
      'occurredAt': instance.occurredAt.toIso8601String(),
    };
