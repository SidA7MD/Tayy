// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transition_input.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$TransitionInputCWProxy {
  TransitionInput to(TransitionInputToEnum to);

  TransitionInput reason(String reason);

  TransitionInput items(List<ItemInput>? items);

  TransitionInput payment(DeliverDone? payment);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `TransitionInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// TransitionInput(...).copyWith(id: 12, name: "My name")
  /// ```
  TransitionInput call({
    TransitionInputToEnum to,
    String reason,
    List<ItemInput>? items,
    DeliverDone? payment,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfTransitionInput.copyWith(...)` or call `instanceOfTransitionInput.copyWith.fieldName(value)` for a single field.
class _$TransitionInputCWProxyImpl implements _$TransitionInputCWProxy {
  const _$TransitionInputCWProxyImpl(this._value);

  final TransitionInput _value;

  @override
  TransitionInput to(TransitionInputToEnum to) => call(to: to);

  @override
  TransitionInput reason(String reason) => call(reason: reason);

  @override
  TransitionInput items(List<ItemInput>? items) => call(items: items);

  @override
  TransitionInput payment(DeliverDone? payment) => call(payment: payment);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `TransitionInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// TransitionInput(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  TransitionInput call({
    Object? to = const $CopyWithPlaceholder(),
    Object? reason = const $CopyWithPlaceholder(),
    Object? items = const $CopyWithPlaceholder(),
    Object? payment = const $CopyWithPlaceholder(),
  }) {
    return TransitionInput(
      to: to == const $CopyWithPlaceholder() || to == null
          ? _value.to
          // ignore: cast_nullable_to_non_nullable
          : to as TransitionInputToEnum,
      reason: reason == const $CopyWithPlaceholder() || reason == null
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as String,
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<ItemInput>?,
      payment: payment == const $CopyWithPlaceholder()
          ? _value.payment
          // ignore: cast_nullable_to_non_nullable
          : payment as DeliverDone?,
    );
  }
}

extension $TransitionInputCopyWith on TransitionInput {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfTransitionInput.copyWith(...)` or `instanceOfTransitionInput.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$TransitionInputCWProxy get copyWith => _$TransitionInputCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TransitionInput _$TransitionInputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('TransitionInput', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['to', 'reason']);
      final val = TransitionInput(
        to: $checkedConvert(
          'to',
          (v) => $enumDecode(
            _$TransitionInputToEnumEnumMap,
            v,
            unknownValue: TransitionInputToEnum.unknownDefaultOpenApi,
          ),
        ),
        reason: $checkedConvert('reason', (v) => v as String),
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>?)
              ?.map((e) => ItemInput.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        payment: $checkedConvert(
          'payment',
          (v) => v == null
              ? null
              : DeliverDone.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$TransitionInputToJson(TransitionInput instance) =>
    <String, dynamic>{
      'to': _$TransitionInputToEnumEnumMap[instance.to]!,
      'reason': instance.reason,
      'items': ?instance.items?.map((e) => e.toJson()).toList(),
      'payment': ?instance.payment?.toJson(),
    };

const _$TransitionInputToEnumEnumMap = {
  TransitionInputToEnum.placed: 'placed',
  TransitionInputToEnum.dispatched: 'dispatched',
  TransitionInputToEnum.pickupEnRoute: 'pickup_en_route',
  TransitionInputToEnum.pickedUp: 'picked_up',
  TransitionInputToEnum.atLaundry: 'at_laundry',
  TransitionInputToEnum.washing: 'washing',
  TransitionInputToEnum.ready: 'ready',
  TransitionInputToEnum.outForDelivery: 'out_for_delivery',
  TransitionInputToEnum.delivered: 'delivered',
  TransitionInputToEnum.cancelled: 'cancelled',
  TransitionInputToEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
