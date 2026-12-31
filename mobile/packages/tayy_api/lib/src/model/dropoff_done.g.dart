// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dropoff_done.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DropoffDoneCWProxy {
  DropoffDone bagLetters(List<String> bagLetters);

  DropoffDone occurredAt(DateTime occurredAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `DropoffDone(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// DropoffDone(...).copyWith(id: 12, name: "My name")
  /// ```
  DropoffDone call({List<String> bagLetters, DateTime occurredAt});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfDropoffDone.copyWith(...)` or call `instanceOfDropoffDone.copyWith.fieldName(value)` for a single field.
class _$DropoffDoneCWProxyImpl implements _$DropoffDoneCWProxy {
  const _$DropoffDoneCWProxyImpl(this._value);

  final DropoffDone _value;

  @override
  DropoffDone bagLetters(List<String> bagLetters) =>
      call(bagLetters: bagLetters);

  @override
  DropoffDone occurredAt(DateTime occurredAt) => call(occurredAt: occurredAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `DropoffDone(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// DropoffDone(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  DropoffDone call({
    Object? bagLetters = const $CopyWithPlaceholder(),
    Object? occurredAt = const $CopyWithPlaceholder(),
  }) {
    return DropoffDone(
      bagLetters:
          bagLetters == const $CopyWithPlaceholder() || bagLetters == null
          ? _value.bagLetters
          // ignore: cast_nullable_to_non_nullable
          : bagLetters as List<String>,
      occurredAt:
          occurredAt == const $CopyWithPlaceholder() || occurredAt == null
          ? _value.occurredAt
          // ignore: cast_nullable_to_non_nullable
          : occurredAt as DateTime,
    );
  }
}

extension $DropoffDoneCopyWith on DropoffDone {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfDropoffDone.copyWith(...)` or `instanceOfDropoffDone.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DropoffDoneCWProxy get copyWith => _$DropoffDoneCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DropoffDone _$DropoffDoneFromJson(Map<String, dynamic> json) =>
    $checkedCreate('DropoffDone', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['bagLetters', 'occurredAt']);
      final val = DropoffDone(
        bagLetters: $checkedConvert(
          'bagLetters',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
        occurredAt: $checkedConvert(
          'occurredAt',
          (v) => DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$DropoffDoneToJson(DropoffDone instance) =>
    <String, dynamic>{
      'bagLetters': instance.bagLetters,
      'occurredAt': instance.occurredAt.toIso8601String(),
    };
