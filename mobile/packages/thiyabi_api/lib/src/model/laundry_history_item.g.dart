// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'laundry_history_item.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LaundryHistoryItemCWProxy {
  LaundryHistoryItem orderId(String orderId);

  LaundryHistoryItem code(String code);

  LaundryHistoryItem readyAt(DateTime readyAt);

  LaundryHistoryItem pieces(int pieces);

  LaundryHistoryItem amount(int amount);

  LaundryHistoryItem payment(LaundryHistoryItemPaymentEnum payment);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `LaundryHistoryItem(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// LaundryHistoryItem(...).copyWith(id: 12, name: "My name")
  /// ```
  LaundryHistoryItem call({
    String orderId,
    String code,
    DateTime readyAt,
    int pieces,
    int amount,
    LaundryHistoryItemPaymentEnum payment,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfLaundryHistoryItem.copyWith(...)` or call `instanceOfLaundryHistoryItem.copyWith.fieldName(value)` for a single field.
class _$LaundryHistoryItemCWProxyImpl implements _$LaundryHistoryItemCWProxy {
  const _$LaundryHistoryItemCWProxyImpl(this._value);

  final LaundryHistoryItem _value;

  @override
  LaundryHistoryItem orderId(String orderId) => call(orderId: orderId);

  @override
  LaundryHistoryItem code(String code) => call(code: code);

  @override
  LaundryHistoryItem readyAt(DateTime readyAt) => call(readyAt: readyAt);

  @override
  LaundryHistoryItem pieces(int pieces) => call(pieces: pieces);

  @override
  LaundryHistoryItem amount(int amount) => call(amount: amount);

  @override
  LaundryHistoryItem payment(LaundryHistoryItemPaymentEnum payment) =>
      call(payment: payment);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `LaundryHistoryItem(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// LaundryHistoryItem(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  LaundryHistoryItem call({
    Object? orderId = const $CopyWithPlaceholder(),
    Object? code = const $CopyWithPlaceholder(),
    Object? readyAt = const $CopyWithPlaceholder(),
    Object? pieces = const $CopyWithPlaceholder(),
    Object? amount = const $CopyWithPlaceholder(),
    Object? payment = const $CopyWithPlaceholder(),
  }) {
    return LaundryHistoryItem(
      orderId: orderId == const $CopyWithPlaceholder() || orderId == null
          ? _value.orderId
          // ignore: cast_nullable_to_non_nullable
          : orderId as String,
      code: code == const $CopyWithPlaceholder() || code == null
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
      readyAt: readyAt == const $CopyWithPlaceholder() || readyAt == null
          ? _value.readyAt
          // ignore: cast_nullable_to_non_nullable
          : readyAt as DateTime,
      pieces: pieces == const $CopyWithPlaceholder() || pieces == null
          ? _value.pieces
          // ignore: cast_nullable_to_non_nullable
          : pieces as int,
      amount: amount == const $CopyWithPlaceholder() || amount == null
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as int,
      payment: payment == const $CopyWithPlaceholder() || payment == null
          ? _value.payment
          // ignore: cast_nullable_to_non_nullable
          : payment as LaundryHistoryItemPaymentEnum,
    );
  }
}

extension $LaundryHistoryItemCopyWith on LaundryHistoryItem {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfLaundryHistoryItem.copyWith(...)` or `instanceOfLaundryHistoryItem.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LaundryHistoryItemCWProxy get copyWith =>
      _$LaundryHistoryItemCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LaundryHistoryItem _$LaundryHistoryItemFromJson(Map<String, dynamic> json) =>
    $checkedCreate('LaundryHistoryItem', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'orderId',
          'code',
          'readyAt',
          'pieces',
          'amount',
          'payment',
        ],
      );
      final val = LaundryHistoryItem(
        orderId: $checkedConvert('orderId', (v) => v as String),
        code: $checkedConvert('code', (v) => v as String),
        readyAt: $checkedConvert('readyAt', (v) => DateTime.parse(v as String)),
        pieces: $checkedConvert('pieces', (v) => (v as num).toInt()),
        amount: $checkedConvert('amount', (v) => (v as num).toInt()),
        payment: $checkedConvert(
          'payment',
          (v) => $enumDecode(
            _$LaundryHistoryItemPaymentEnumEnumMap,
            v,
            unknownValue: LaundryHistoryItemPaymentEnum.unknownDefaultOpenApi,
          ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$LaundryHistoryItemToJson(LaundryHistoryItem instance) =>
    <String, dynamic>{
      'orderId': instance.orderId,
      'code': instance.code,
      'readyAt': instance.readyAt.toIso8601String(),
      'pieces': instance.pieces,
      'amount': instance.amount,
      'payment': _$LaundryHistoryItemPaymentEnumEnumMap[instance.payment]!,
    };

const _$LaundryHistoryItemPaymentEnumEnumMap = {
  LaundryHistoryItemPaymentEnum.waiting: 'waiting',
  LaundryHistoryItemPaymentEnum.prepared: 'prepared',
  LaundryHistoryItemPaymentEnum.paid: 'paid',
  LaundryHistoryItemPaymentEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
