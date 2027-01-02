// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'evening_laundry.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$EveningLaundryCWProxy {
  EveningLaundry id(String id);

  EveningLaundry name(String name);

  EveningLaundry phone(String phone);

  EveningLaundry toLeave(int toLeave);

  EveningLaundry bagsToLeave(int bagsToLeave);

  EveningLaundry ready(int ready);

  EveningLaundry due(int due);

  EveningLaundry notReady(List<String> notReady);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `EveningLaundry(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// EveningLaundry(...).copyWith(id: 12, name: "My name")
  /// ```
  EveningLaundry call({
    String id,
    String name,
    String phone,
    int toLeave,
    int bagsToLeave,
    int ready,
    int due,
    List<String> notReady,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfEveningLaundry.copyWith(...)` or call `instanceOfEveningLaundry.copyWith.fieldName(value)` for a single field.
class _$EveningLaundryCWProxyImpl implements _$EveningLaundryCWProxy {
  const _$EveningLaundryCWProxyImpl(this._value);

  final EveningLaundry _value;

  @override
  EveningLaundry id(String id) => call(id: id);

  @override
  EveningLaundry name(String name) => call(name: name);

  @override
  EveningLaundry phone(String phone) => call(phone: phone);

  @override
  EveningLaundry toLeave(int toLeave) => call(toLeave: toLeave);

  @override
  EveningLaundry bagsToLeave(int bagsToLeave) => call(bagsToLeave: bagsToLeave);

  @override
  EveningLaundry ready(int ready) => call(ready: ready);

  @override
  EveningLaundry due(int due) => call(due: due);

  @override
  EveningLaundry notReady(List<String> notReady) => call(notReady: notReady);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `EveningLaundry(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// EveningLaundry(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  EveningLaundry call({
    Object? id = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? phone = const $CopyWithPlaceholder(),
    Object? toLeave = const $CopyWithPlaceholder(),
    Object? bagsToLeave = const $CopyWithPlaceholder(),
    Object? ready = const $CopyWithPlaceholder(),
    Object? due = const $CopyWithPlaceholder(),
    Object? notReady = const $CopyWithPlaceholder(),
  }) {
    return EveningLaundry(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      name: name == const $CopyWithPlaceholder() || name == null
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      phone: phone == const $CopyWithPlaceholder() || phone == null
          ? _value.phone
          // ignore: cast_nullable_to_non_nullable
          : phone as String,
      toLeave: toLeave == const $CopyWithPlaceholder() || toLeave == null
          ? _value.toLeave
          // ignore: cast_nullable_to_non_nullable
          : toLeave as int,
      bagsToLeave:
          bagsToLeave == const $CopyWithPlaceholder() || bagsToLeave == null
          ? _value.bagsToLeave
          // ignore: cast_nullable_to_non_nullable
          : bagsToLeave as int,
      ready: ready == const $CopyWithPlaceholder() || ready == null
          ? _value.ready
          // ignore: cast_nullable_to_non_nullable
          : ready as int,
      due: due == const $CopyWithPlaceholder() || due == null
          ? _value.due
          // ignore: cast_nullable_to_non_nullable
          : due as int,
      notReady: notReady == const $CopyWithPlaceholder() || notReady == null
          ? _value.notReady
          // ignore: cast_nullable_to_non_nullable
          : notReady as List<String>,
    );
  }
}

extension $EveningLaundryCopyWith on EveningLaundry {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfEveningLaundry.copyWith(...)` or `instanceOfEveningLaundry.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$EveningLaundryCWProxy get copyWith => _$EveningLaundryCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EveningLaundry _$EveningLaundryFromJson(Map<String, dynamic> json) =>
    $checkedCreate('EveningLaundry', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'name',
          'phone',
          'toLeave',
          'bagsToLeave',
          'ready',
          'due',
          'notReady',
        ],
      );
      final val = EveningLaundry(
        id: $checkedConvert('id', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        phone: $checkedConvert('phone', (v) => v as String),
        toLeave: $checkedConvert('toLeave', (v) => (v as num).toInt()),
        bagsToLeave: $checkedConvert('bagsToLeave', (v) => (v as num).toInt()),
        ready: $checkedConvert('ready', (v) => (v as num).toInt()),
        due: $checkedConvert('due', (v) => (v as num).toInt()),
        notReady: $checkedConvert(
          'notReady',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$EveningLaundryToJson(EveningLaundry instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'phone': instance.phone,
      'toLeave': instance.toLeave,
      'bagsToLeave': instance.bagsToLeave,
      'ready': instance.ready,
      'due': instance.due,
      'notReady': instance.notReady,
    };
