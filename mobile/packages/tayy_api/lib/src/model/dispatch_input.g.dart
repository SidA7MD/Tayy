// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dispatch_input.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DispatchInputCWProxy {
  DispatchInput laundryId(String laundryId);

  DispatchInput driverId(String driverId);

  DispatchInput acceptOverCapacity(bool? acceptOverCapacity);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `DispatchInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// DispatchInput(...).copyWith(id: 12, name: "My name")
  /// ```
  DispatchInput call({
    String laundryId,
    String driverId,
    bool? acceptOverCapacity,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfDispatchInput.copyWith(...)` or call `instanceOfDispatchInput.copyWith.fieldName(value)` for a single field.
class _$DispatchInputCWProxyImpl implements _$DispatchInputCWProxy {
  const _$DispatchInputCWProxyImpl(this._value);

  final DispatchInput _value;

  @override
  DispatchInput laundryId(String laundryId) => call(laundryId: laundryId);

  @override
  DispatchInput driverId(String driverId) => call(driverId: driverId);

  @override
  DispatchInput acceptOverCapacity(bool? acceptOverCapacity) =>
      call(acceptOverCapacity: acceptOverCapacity);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `DispatchInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// DispatchInput(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  DispatchInput call({
    Object? laundryId = const $CopyWithPlaceholder(),
    Object? driverId = const $CopyWithPlaceholder(),
    Object? acceptOverCapacity = const $CopyWithPlaceholder(),
  }) {
    return DispatchInput(
      laundryId: laundryId == const $CopyWithPlaceholder() || laundryId == null
          ? _value.laundryId
          // ignore: cast_nullable_to_non_nullable
          : laundryId as String,
      driverId: driverId == const $CopyWithPlaceholder() || driverId == null
          ? _value.driverId
          // ignore: cast_nullable_to_non_nullable
          : driverId as String,
      acceptOverCapacity: acceptOverCapacity == const $CopyWithPlaceholder()
          ? _value.acceptOverCapacity
          // ignore: cast_nullable_to_non_nullable
          : acceptOverCapacity as bool?,
    );
  }
}

extension $DispatchInputCopyWith on DispatchInput {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfDispatchInput.copyWith(...)` or `instanceOfDispatchInput.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DispatchInputCWProxy get copyWith => _$DispatchInputCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DispatchInput _$DispatchInputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('DispatchInput', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['laundryId', 'driverId']);
      final val = DispatchInput(
        laundryId: $checkedConvert('laundryId', (v) => v as String),
        driverId: $checkedConvert('driverId', (v) => v as String),
        acceptOverCapacity: $checkedConvert(
          'acceptOverCapacity',
          (v) => v as bool?,
        ),
      );
      return val;
    });

Map<String, dynamic> _$DispatchInputToJson(DispatchInput instance) =>
    <String, dynamic>{
      'laundryId': instance.laundryId,
      'driverId': instance.driverId,
      'acceptOverCapacity': ?instance.acceptOverCapacity,
    };
