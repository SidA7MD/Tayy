// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'evening_count.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$EveningCountCWProxy {
  EveningCount total(int total);

  EveningCount done(int done);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `EveningCount(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// EveningCount(...).copyWith(id: 12, name: "My name")
  /// ```
  EveningCount call({int total, int done});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfEveningCount.copyWith(...)` or call `instanceOfEveningCount.copyWith.fieldName(value)` for a single field.
class _$EveningCountCWProxyImpl implements _$EveningCountCWProxy {
  const _$EveningCountCWProxyImpl(this._value);

  final EveningCount _value;

  @override
  EveningCount total(int total) => call(total: total);

  @override
  EveningCount done(int done) => call(done: done);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `EveningCount(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// EveningCount(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  EveningCount call({
    Object? total = const $CopyWithPlaceholder(),
    Object? done = const $CopyWithPlaceholder(),
  }) {
    return EveningCount(
      total: total == const $CopyWithPlaceholder() || total == null
          ? _value.total
          // ignore: cast_nullable_to_non_nullable
          : total as int,
      done: done == const $CopyWithPlaceholder() || done == null
          ? _value.done
          // ignore: cast_nullable_to_non_nullable
          : done as int,
    );
  }
}

extension $EveningCountCopyWith on EveningCount {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfEveningCount.copyWith(...)` or `instanceOfEveningCount.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$EveningCountCWProxy get copyWith => _$EveningCountCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EveningCount _$EveningCountFromJson(Map<String, dynamic> json) =>
    $checkedCreate('EveningCount', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['total', 'done']);
      final val = EveningCount(
        total: $checkedConvert('total', (v) => (v as num).toInt()),
        done: $checkedConvert('done', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$EveningCountToJson(EveningCount instance) =>
    <String, dynamic>{'total': instance.total, 'done': instance.done};
