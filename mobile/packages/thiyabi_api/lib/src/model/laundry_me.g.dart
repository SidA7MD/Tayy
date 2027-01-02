// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'laundry_me.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LaundryMeCWProxy {
  LaundryMe id(String id);

  LaundryMe name(Name name);

  LaundryMe acceptingJobs(bool acceptingJobs);

  LaundryMe dailyCapacity(int dailyCapacity);

  LaundryMe loadToday(int loadToday);

  LaundryMe warnAt(DateTime? warnAt);

  LaundryMe visitAt(DateTime? visitAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `LaundryMe(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// LaundryMe(...).copyWith(id: 12, name: "My name")
  /// ```
  LaundryMe call({
    String id,
    Name name,
    bool acceptingJobs,
    int dailyCapacity,
    int loadToday,
    DateTime? warnAt,
    DateTime? visitAt,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfLaundryMe.copyWith(...)` or call `instanceOfLaundryMe.copyWith.fieldName(value)` for a single field.
class _$LaundryMeCWProxyImpl implements _$LaundryMeCWProxy {
  const _$LaundryMeCWProxyImpl(this._value);

  final LaundryMe _value;

  @override
  LaundryMe id(String id) => call(id: id);

  @override
  LaundryMe name(Name name) => call(name: name);

  @override
  LaundryMe acceptingJobs(bool acceptingJobs) =>
      call(acceptingJobs: acceptingJobs);

  @override
  LaundryMe dailyCapacity(int dailyCapacity) =>
      call(dailyCapacity: dailyCapacity);

  @override
  LaundryMe loadToday(int loadToday) => call(loadToday: loadToday);

  @override
  LaundryMe warnAt(DateTime? warnAt) => call(warnAt: warnAt);

  @override
  LaundryMe visitAt(DateTime? visitAt) => call(visitAt: visitAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `LaundryMe(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// LaundryMe(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  LaundryMe call({
    Object? id = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? acceptingJobs = const $CopyWithPlaceholder(),
    Object? dailyCapacity = const $CopyWithPlaceholder(),
    Object? loadToday = const $CopyWithPlaceholder(),
    Object? warnAt = const $CopyWithPlaceholder(),
    Object? visitAt = const $CopyWithPlaceholder(),
  }) {
    return LaundryMe(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      name: name == const $CopyWithPlaceholder() || name == null
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as Name,
      acceptingJobs:
          acceptingJobs == const $CopyWithPlaceholder() || acceptingJobs == null
          ? _value.acceptingJobs
          // ignore: cast_nullable_to_non_nullable
          : acceptingJobs as bool,
      dailyCapacity:
          dailyCapacity == const $CopyWithPlaceholder() || dailyCapacity == null
          ? _value.dailyCapacity
          // ignore: cast_nullable_to_non_nullable
          : dailyCapacity as int,
      loadToday: loadToday == const $CopyWithPlaceholder() || loadToday == null
          ? _value.loadToday
          // ignore: cast_nullable_to_non_nullable
          : loadToday as int,
      warnAt: warnAt == const $CopyWithPlaceholder()
          ? _value.warnAt
          // ignore: cast_nullable_to_non_nullable
          : warnAt as DateTime?,
      visitAt: visitAt == const $CopyWithPlaceholder()
          ? _value.visitAt
          // ignore: cast_nullable_to_non_nullable
          : visitAt as DateTime?,
    );
  }
}

extension $LaundryMeCopyWith on LaundryMe {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfLaundryMe.copyWith(...)` or `instanceOfLaundryMe.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LaundryMeCWProxy get copyWith => _$LaundryMeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LaundryMe _$LaundryMeFromJson(Map<String, dynamic> json) =>
    $checkedCreate('LaundryMe', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'name',
          'acceptingJobs',
          'dailyCapacity',
          'loadToday',
          'warnAt',
          'visitAt',
        ],
      );
      final val = LaundryMe(
        id: $checkedConvert('id', (v) => v as String),
        name: $checkedConvert(
          'name',
          (v) => Name.fromJson(v as Map<String, dynamic>),
        ),
        acceptingJobs: $checkedConvert('acceptingJobs', (v) => v as bool),
        dailyCapacity: $checkedConvert(
          'dailyCapacity',
          (v) => (v as num).toInt(),
        ),
        loadToday: $checkedConvert('loadToday', (v) => (v as num).toInt()),
        warnAt: $checkedConvert(
          'warnAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        visitAt: $checkedConvert(
          'visitAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$LaundryMeToJson(LaundryMe instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name.toJson(),
  'acceptingJobs': instance.acceptingJobs,
  'dailyCapacity': instance.dailyCapacity,
  'loadToday': instance.loadToday,
  'warnAt': instance.warnAt?.toIso8601String(),
  'visitAt': instance.visitAt?.toIso8601String(),
};
