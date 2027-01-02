// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'evening_send.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$EveningSendCWProxy {
  EveningSend laundryId(String? laundryId);

  EveningSend driverId(String? driverId);

  EveningSend acceptOverCapacity(bool? acceptOverCapacity);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `EveningSend(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// EveningSend(...).copyWith(id: 12, name: "My name")
  /// ```
  EveningSend call({
    String? laundryId,
    String? driverId,
    bool? acceptOverCapacity,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfEveningSend.copyWith(...)` or call `instanceOfEveningSend.copyWith.fieldName(value)` for a single field.
class _$EveningSendCWProxyImpl implements _$EveningSendCWProxy {
  const _$EveningSendCWProxyImpl(this._value);

  final EveningSend _value;

  @override
  EveningSend laundryId(String? laundryId) => call(laundryId: laundryId);

  @override
  EveningSend driverId(String? driverId) => call(driverId: driverId);

  @override
  EveningSend acceptOverCapacity(bool? acceptOverCapacity) =>
      call(acceptOverCapacity: acceptOverCapacity);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `EveningSend(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// EveningSend(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  EveningSend call({
    Object? laundryId = const $CopyWithPlaceholder(),
    Object? driverId = const $CopyWithPlaceholder(),
    Object? acceptOverCapacity = const $CopyWithPlaceholder(),
  }) {
    return EveningSend(
      laundryId: laundryId == const $CopyWithPlaceholder()
          ? _value.laundryId
          // ignore: cast_nullable_to_non_nullable
          : laundryId as String?,
      driverId: driverId == const $CopyWithPlaceholder()
          ? _value.driverId
          // ignore: cast_nullable_to_non_nullable
          : driverId as String?,
      acceptOverCapacity: acceptOverCapacity == const $CopyWithPlaceholder()
          ? _value.acceptOverCapacity
          // ignore: cast_nullable_to_non_nullable
          : acceptOverCapacity as bool?,
    );
  }
}

extension $EveningSendCopyWith on EveningSend {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfEveningSend.copyWith(...)` or `instanceOfEveningSend.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$EveningSendCWProxy get copyWith => _$EveningSendCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EveningSend _$EveningSendFromJson(Map<String, dynamic> json) =>
    $checkedCreate('EveningSend', json, ($checkedConvert) {
      final val = EveningSend(
        laundryId: $checkedConvert('laundryId', (v) => v as String?),
        driverId: $checkedConvert('driverId', (v) => v as String?),
        acceptOverCapacity: $checkedConvert(
          'acceptOverCapacity',
          (v) => v as bool?,
        ),
      );
      return val;
    });

Map<String, dynamic> _$EveningSendToJson(EveningSend instance) =>
    <String, dynamic>{
      'laundryId': ?instance.laundryId,
      'driverId': ?instance.driverId,
      'acceptOverCapacity': ?instance.acceptOverCapacity,
    };
