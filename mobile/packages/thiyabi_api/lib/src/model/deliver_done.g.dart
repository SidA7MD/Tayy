// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'deliver_done.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DeliverDoneCWProxy {
  DeliverDone method(DeliverDoneMethodEnum method);

  DeliverDone amount(int amount);

  DeliverDone reference(String? reference);

  DeliverDone occurredAt(DateTime occurredAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `DeliverDone(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// DeliverDone(...).copyWith(id: 12, name: "My name")
  /// ```
  DeliverDone call({
    DeliverDoneMethodEnum method,
    int amount,
    String? reference,
    DateTime occurredAt,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfDeliverDone.copyWith(...)` or call `instanceOfDeliverDone.copyWith.fieldName(value)` for a single field.
class _$DeliverDoneCWProxyImpl implements _$DeliverDoneCWProxy {
  const _$DeliverDoneCWProxyImpl(this._value);

  final DeliverDone _value;

  @override
  DeliverDone method(DeliverDoneMethodEnum method) => call(method: method);

  @override
  DeliverDone amount(int amount) => call(amount: amount);

  @override
  DeliverDone reference(String? reference) => call(reference: reference);

  @override
  DeliverDone occurredAt(DateTime occurredAt) => call(occurredAt: occurredAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `DeliverDone(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// DeliverDone(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  DeliverDone call({
    Object? method = const $CopyWithPlaceholder(),
    Object? amount = const $CopyWithPlaceholder(),
    Object? reference = const $CopyWithPlaceholder(),
    Object? occurredAt = const $CopyWithPlaceholder(),
  }) {
    return DeliverDone(
      method: method == const $CopyWithPlaceholder() || method == null
          ? _value.method
          // ignore: cast_nullable_to_non_nullable
          : method as DeliverDoneMethodEnum,
      amount: amount == const $CopyWithPlaceholder() || amount == null
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as int,
      reference: reference == const $CopyWithPlaceholder()
          ? _value.reference
          // ignore: cast_nullable_to_non_nullable
          : reference as String?,
      occurredAt:
          occurredAt == const $CopyWithPlaceholder() || occurredAt == null
          ? _value.occurredAt
          // ignore: cast_nullable_to_non_nullable
          : occurredAt as DateTime,
    );
  }
}

extension $DeliverDoneCopyWith on DeliverDone {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfDeliverDone.copyWith(...)` or `instanceOfDeliverDone.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DeliverDoneCWProxy get copyWith => _$DeliverDoneCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DeliverDone _$DeliverDoneFromJson(Map<String, dynamic> json) =>
    $checkedCreate('DeliverDone', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['method', 'amount', 'occurredAt']);
      final val = DeliverDone(
        method: $checkedConvert(
          'method',
          (v) => $enumDecode(
            _$DeliverDoneMethodEnumEnumMap,
            v,
            unknownValue: DeliverDoneMethodEnum.unknownDefaultOpenApi,
          ),
        ),
        amount: $checkedConvert('amount', (v) => (v as num).toInt()),
        reference: $checkedConvert('reference', (v) => v as String?),
        occurredAt: $checkedConvert(
          'occurredAt',
          (v) => DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$DeliverDoneToJson(DeliverDone instance) =>
    <String, dynamic>{
      'method': _$DeliverDoneMethodEnumEnumMap[instance.method]!,
      'amount': instance.amount,
      'reference': ?instance.reference,
      'occurredAt': instance.occurredAt.toIso8601String(),
    };

const _$DeliverDoneMethodEnumEnumMap = {
  DeliverDoneMethodEnum.cash: 'cash',
  DeliverDoneMethodEnum.bankily: 'bankily',
  DeliverDoneMethodEnum.alreadyPaid: 'already_paid',
  DeliverDoneMethodEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
