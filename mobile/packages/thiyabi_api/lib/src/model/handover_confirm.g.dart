// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'handover_confirm.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$HandoverConfirmCWProxy {
  HandoverConfirm counted(int counted);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `HandoverConfirm(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// HandoverConfirm(...).copyWith(id: 12, name: "My name")
  /// ```
  HandoverConfirm call({int counted});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfHandoverConfirm.copyWith(...)` or call `instanceOfHandoverConfirm.copyWith.fieldName(value)` for a single field.
class _$HandoverConfirmCWProxyImpl implements _$HandoverConfirmCWProxy {
  const _$HandoverConfirmCWProxyImpl(this._value);

  final HandoverConfirm _value;

  @override
  HandoverConfirm counted(int counted) => call(counted: counted);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `HandoverConfirm(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// HandoverConfirm(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  HandoverConfirm call({Object? counted = const $CopyWithPlaceholder()}) {
    return HandoverConfirm(
      counted: counted == const $CopyWithPlaceholder() || counted == null
          ? _value.counted
          // ignore: cast_nullable_to_non_nullable
          : counted as int,
    );
  }
}

extension $HandoverConfirmCopyWith on HandoverConfirm {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfHandoverConfirm.copyWith(...)` or `instanceOfHandoverConfirm.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$HandoverConfirmCWProxy get copyWith => _$HandoverConfirmCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HandoverConfirm _$HandoverConfirmFromJson(Map<String, dynamic> json) =>
    $checkedCreate('HandoverConfirm', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['counted']);
      final val = HandoverConfirm(
        counted: $checkedConvert('counted', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$HandoverConfirmToJson(HandoverConfirm instance) =>
    <String, dynamic>{'counted': instance.counted};
