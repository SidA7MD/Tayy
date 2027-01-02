// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'evening_sent.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$EveningSentCWProxy {
  EveningSent sent(int sent);

  EveningSent notSent(List<NotSent> notSent);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `EveningSent(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// EveningSent(...).copyWith(id: 12, name: "My name")
  /// ```
  EveningSent call({int sent, List<NotSent> notSent});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfEveningSent.copyWith(...)` or call `instanceOfEveningSent.copyWith.fieldName(value)` for a single field.
class _$EveningSentCWProxyImpl implements _$EveningSentCWProxy {
  const _$EveningSentCWProxyImpl(this._value);

  final EveningSent _value;

  @override
  EveningSent sent(int sent) => call(sent: sent);

  @override
  EveningSent notSent(List<NotSent> notSent) => call(notSent: notSent);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `EveningSent(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// EveningSent(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  EveningSent call({
    Object? sent = const $CopyWithPlaceholder(),
    Object? notSent = const $CopyWithPlaceholder(),
  }) {
    return EveningSent(
      sent: sent == const $CopyWithPlaceholder() || sent == null
          ? _value.sent
          // ignore: cast_nullable_to_non_nullable
          : sent as int,
      notSent: notSent == const $CopyWithPlaceholder() || notSent == null
          ? _value.notSent
          // ignore: cast_nullable_to_non_nullable
          : notSent as List<NotSent>,
    );
  }
}

extension $EveningSentCopyWith on EveningSent {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfEveningSent.copyWith(...)` or `instanceOfEveningSent.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$EveningSentCWProxy get copyWith => _$EveningSentCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EveningSent _$EveningSentFromJson(Map<String, dynamic> json) =>
    $checkedCreate('EveningSent', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['sent', 'notSent']);
      final val = EveningSent(
        sent: $checkedConvert('sent', (v) => (v as num).toInt()),
        notSent: $checkedConvert(
          'notSent',
          (v) => (v as List<dynamic>)
              .map((e) => NotSent.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$EveningSentToJson(EveningSent instance) =>
    <String, dynamic>{
      'sent': instance.sent,
      'notSent': instance.notSent.map((e) => e.toJson()).toList(),
    };
