// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'slot_closure.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SlotClosureCWProxy {
  SlotClosure from(DateTime from);

  SlotClosure to(DateTime to);

  SlotClosure reason(String reason);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `SlotClosure(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// SlotClosure(...).copyWith(id: 12, name: "My name")
  /// ```
  SlotClosure call({DateTime from, DateTime to, String reason});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfSlotClosure.copyWith(...)` or call `instanceOfSlotClosure.copyWith.fieldName(value)` for a single field.
class _$SlotClosureCWProxyImpl implements _$SlotClosureCWProxy {
  const _$SlotClosureCWProxyImpl(this._value);

  final SlotClosure _value;

  @override
  SlotClosure from(DateTime from) => call(from: from);

  @override
  SlotClosure to(DateTime to) => call(to: to);

  @override
  SlotClosure reason(String reason) => call(reason: reason);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `SlotClosure(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// SlotClosure(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  SlotClosure call({
    Object? from = const $CopyWithPlaceholder(),
    Object? to = const $CopyWithPlaceholder(),
    Object? reason = const $CopyWithPlaceholder(),
  }) {
    return SlotClosure(
      from: from == const $CopyWithPlaceholder() || from == null
          ? _value.from
          // ignore: cast_nullable_to_non_nullable
          : from as DateTime,
      to: to == const $CopyWithPlaceholder() || to == null
          ? _value.to
          // ignore: cast_nullable_to_non_nullable
          : to as DateTime,
      reason: reason == const $CopyWithPlaceholder() || reason == null
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as String,
    );
  }
}

extension $SlotClosureCopyWith on SlotClosure {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfSlotClosure.copyWith(...)` or `instanceOfSlotClosure.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SlotClosureCWProxy get copyWith => _$SlotClosureCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SlotClosure _$SlotClosureFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SlotClosure', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['from', 'to', 'reason']);
      final val = SlotClosure(
        from: $checkedConvert('from', (v) => DateTime.parse(v as String)),
        to: $checkedConvert('to', (v) => DateTime.parse(v as String)),
        reason: $checkedConvert('reason', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$SlotClosureToJson(SlotClosure instance) =>
    <String, dynamic>{
      'from': instance.from.toIso8601String(),
      'to': instance.to.toIso8601String(),
      'reason': instance.reason,
    };
