// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_problem.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$OrderProblemCWProxy {
  OrderProblem id(String id);

  OrderProblem number(int number);

  OrderProblem type(String type);

  OrderProblem source_(OrderProblemSource_Enum source_);

  OrderProblem reason(String? reason);

  OrderProblem note(String? note);

  OrderProblem photos(int photos);

  OrderProblem createdAt(DateTime createdAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `OrderProblem(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// OrderProblem(...).copyWith(id: 12, name: "My name")
  /// ```
  OrderProblem call({
    String id,
    int number,
    String type,
    OrderProblemSource_Enum source_,
    String? reason,
    String? note,
    int photos,
    DateTime createdAt,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfOrderProblem.copyWith(...)` or call `instanceOfOrderProblem.copyWith.fieldName(value)` for a single field.
class _$OrderProblemCWProxyImpl implements _$OrderProblemCWProxy {
  const _$OrderProblemCWProxyImpl(this._value);

  final OrderProblem _value;

  @override
  OrderProblem id(String id) => call(id: id);

  @override
  OrderProblem number(int number) => call(number: number);

  @override
  OrderProblem type(String type) => call(type: type);

  @override
  OrderProblem source_(OrderProblemSource_Enum source_) =>
      call(source_: source_);

  @override
  OrderProblem reason(String? reason) => call(reason: reason);

  @override
  OrderProblem note(String? note) => call(note: note);

  @override
  OrderProblem photos(int photos) => call(photos: photos);

  @override
  OrderProblem createdAt(DateTime createdAt) => call(createdAt: createdAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `OrderProblem(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// OrderProblem(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  OrderProblem call({
    Object? id = const $CopyWithPlaceholder(),
    Object? number = const $CopyWithPlaceholder(),
    Object? type = const $CopyWithPlaceholder(),
    Object? source_ = const $CopyWithPlaceholder(),
    Object? reason = const $CopyWithPlaceholder(),
    Object? note = const $CopyWithPlaceholder(),
    Object? photos = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
  }) {
    return OrderProblem(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      number: number == const $CopyWithPlaceholder() || number == null
          ? _value.number
          // ignore: cast_nullable_to_non_nullable
          : number as int,
      type: type == const $CopyWithPlaceholder() || type == null
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as String,
      source_: source_ == const $CopyWithPlaceholder() || source_ == null
          ? _value.source_
          // ignore: cast_nullable_to_non_nullable
          : source_ as OrderProblemSource_Enum,
      reason: reason == const $CopyWithPlaceholder()
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as String?,
      note: note == const $CopyWithPlaceholder()
          ? _value.note
          // ignore: cast_nullable_to_non_nullable
          : note as String?,
      photos: photos == const $CopyWithPlaceholder() || photos == null
          ? _value.photos
          // ignore: cast_nullable_to_non_nullable
          : photos as int,
      createdAt: createdAt == const $CopyWithPlaceholder() || createdAt == null
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
    );
  }
}

extension $OrderProblemCopyWith on OrderProblem {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfOrderProblem.copyWith(...)` or `instanceOfOrderProblem.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$OrderProblemCWProxy get copyWith => _$OrderProblemCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderProblem _$OrderProblemFromJson(Map<String, dynamic> json) =>
    $checkedCreate('OrderProblem', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'number',
          'type',
          'source',
          'reason',
          'note',
          'photos',
          'createdAt',
        ],
      );
      final val = OrderProblem(
        id: $checkedConvert('id', (v) => v as String),
        number: $checkedConvert('number', (v) => (v as num).toInt()),
        type: $checkedConvert('type', (v) => v as String),
        source_: $checkedConvert(
          'source',
          (v) => $enumDecode(
            _$OrderProblemSource_EnumEnumMap,
            v,
            unknownValue: OrderProblemSource_Enum.unknownDefaultOpenApi,
          ),
        ),
        reason: $checkedConvert('reason', (v) => v as String?),
        note: $checkedConvert('note', (v) => v as String?),
        photos: $checkedConvert('photos', (v) => (v as num).toInt()),
        createdAt: $checkedConvert(
          'createdAt',
          (v) => DateTime.parse(v as String),
        ),
      );
      return val;
    }, fieldKeyMap: const {'source_': 'source'});

Map<String, dynamic> _$OrderProblemToJson(OrderProblem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'number': instance.number,
      'type': instance.type,
      'source': _$OrderProblemSource_EnumEnumMap[instance.source_]!,
      'reason': instance.reason,
      'note': instance.note,
      'photos': instance.photos,
      'createdAt': instance.createdAt.toIso8601String(),
    };

const _$OrderProblemSource_EnumEnumMap = {
  OrderProblemSource_Enum.customer: 'customer',
  OrderProblemSource_Enum.driver: 'driver',
  OrderProblemSource_Enum.laundry: 'laundry',
  OrderProblemSource_Enum.admin: 'admin',
  OrderProblemSource_Enum.system: 'system',
  OrderProblemSource_Enum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
