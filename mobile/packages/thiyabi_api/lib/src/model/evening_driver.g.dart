// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'evening_driver.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$EveningDriverCWProxy {
  EveningDriver id(String id);

  EveningDriver name(String name);

  EveningDriver onDuty(bool onDuty);

  EveningDriver left(int left);

  EveningDriver lastVisit(DateTime? lastVisit);

  EveningDriver tooLong(bool tooLong);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `EveningDriver(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// EveningDriver(...).copyWith(id: 12, name: "My name")
  /// ```
  EveningDriver call({
    String id,
    String name,
    bool onDuty,
    int left,
    DateTime? lastVisit,
    bool tooLong,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfEveningDriver.copyWith(...)` or call `instanceOfEveningDriver.copyWith.fieldName(value)` for a single field.
class _$EveningDriverCWProxyImpl implements _$EveningDriverCWProxy {
  const _$EveningDriverCWProxyImpl(this._value);

  final EveningDriver _value;

  @override
  EveningDriver id(String id) => call(id: id);

  @override
  EveningDriver name(String name) => call(name: name);

  @override
  EveningDriver onDuty(bool onDuty) => call(onDuty: onDuty);

  @override
  EveningDriver left(int left) => call(left: left);

  @override
  EveningDriver lastVisit(DateTime? lastVisit) => call(lastVisit: lastVisit);

  @override
  EveningDriver tooLong(bool tooLong) => call(tooLong: tooLong);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `EveningDriver(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// EveningDriver(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  EveningDriver call({
    Object? id = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? onDuty = const $CopyWithPlaceholder(),
    Object? left = const $CopyWithPlaceholder(),
    Object? lastVisit = const $CopyWithPlaceholder(),
    Object? tooLong = const $CopyWithPlaceholder(),
  }) {
    return EveningDriver(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      name: name == const $CopyWithPlaceholder() || name == null
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      onDuty: onDuty == const $CopyWithPlaceholder() || onDuty == null
          ? _value.onDuty
          // ignore: cast_nullable_to_non_nullable
          : onDuty as bool,
      left: left == const $CopyWithPlaceholder() || left == null
          ? _value.left
          // ignore: cast_nullable_to_non_nullable
          : left as int,
      lastVisit: lastVisit == const $CopyWithPlaceholder()
          ? _value.lastVisit
          // ignore: cast_nullable_to_non_nullable
          : lastVisit as DateTime?,
      tooLong: tooLong == const $CopyWithPlaceholder() || tooLong == null
          ? _value.tooLong
          // ignore: cast_nullable_to_non_nullable
          : tooLong as bool,
    );
  }
}

extension $EveningDriverCopyWith on EveningDriver {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfEveningDriver.copyWith(...)` or `instanceOfEveningDriver.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$EveningDriverCWProxy get copyWith => _$EveningDriverCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EveningDriver _$EveningDriverFromJson(Map<String, dynamic> json) =>
    $checkedCreate('EveningDriver', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'name',
          'onDuty',
          'left',
          'lastVisit',
          'tooLong',
        ],
      );
      final val = EveningDriver(
        id: $checkedConvert('id', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        onDuty: $checkedConvert('onDuty', (v) => v as bool),
        left: $checkedConvert('left', (v) => (v as num).toInt()),
        lastVisit: $checkedConvert(
          'lastVisit',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        tooLong: $checkedConvert('tooLong', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$EveningDriverToJson(EveningDriver instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'onDuty': instance.onDuty,
      'left': instance.left,
      'lastVisit': instance.lastVisit?.toIso8601String(),
      'tooLong': instance.tooLong,
    };
