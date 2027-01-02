// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'arrival.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ArrivalCWProxy {
  Arrival from(DateTime from);

  Arrival to(DateTime to);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Arrival(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Arrival(...).copyWith(id: 12, name: "My name")
  /// ```
  Arrival call({DateTime from, DateTime to});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfArrival.copyWith(...)` or call `instanceOfArrival.copyWith.fieldName(value)` for a single field.
class _$ArrivalCWProxyImpl implements _$ArrivalCWProxy {
  const _$ArrivalCWProxyImpl(this._value);

  final Arrival _value;

  @override
  Arrival from(DateTime from) => call(from: from);

  @override
  Arrival to(DateTime to) => call(to: to);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Arrival(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Arrival(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  Arrival call({
    Object? from = const $CopyWithPlaceholder(),
    Object? to = const $CopyWithPlaceholder(),
  }) {
    return Arrival(
      from: from == const $CopyWithPlaceholder() || from == null
          ? _value.from
          // ignore: cast_nullable_to_non_nullable
          : from as DateTime,
      to: to == const $CopyWithPlaceholder() || to == null
          ? _value.to
          // ignore: cast_nullable_to_non_nullable
          : to as DateTime,
    );
  }
}

extension $ArrivalCopyWith on Arrival {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfArrival.copyWith(...)` or `instanceOfArrival.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ArrivalCWProxy get copyWith => _$ArrivalCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Arrival _$ArrivalFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Arrival', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['from', 'to']);
      final val = Arrival(
        from: $checkedConvert('from', (v) => DateTime.parse(v as String)),
        to: $checkedConvert('to', (v) => DateTime.parse(v as String)),
      );
      return val;
    });

Map<String, dynamic> _$ArrivalToJson(Arrival instance) => <String, dynamic>{
  'from': instance.from.toIso8601String(),
  'to': instance.to.toIso8601String(),
};
