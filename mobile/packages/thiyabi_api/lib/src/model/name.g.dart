// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'name.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$NameCWProxy {
  Name ar(String ar);

  Name fr(String fr);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Name(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Name(...).copyWith(id: 12, name: "My name")
  /// ```
  Name call({String ar, String fr});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfName.copyWith(...)` or call `instanceOfName.copyWith.fieldName(value)` for a single field.
class _$NameCWProxyImpl implements _$NameCWProxy {
  const _$NameCWProxyImpl(this._value);

  final Name _value;

  @override
  Name ar(String ar) => call(ar: ar);

  @override
  Name fr(String fr) => call(fr: fr);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Name(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Name(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  Name call({
    Object? ar = const $CopyWithPlaceholder(),
    Object? fr = const $CopyWithPlaceholder(),
  }) {
    return Name(
      ar: ar == const $CopyWithPlaceholder() || ar == null
          ? _value.ar
          // ignore: cast_nullable_to_non_nullable
          : ar as String,
      fr: fr == const $CopyWithPlaceholder() || fr == null
          ? _value.fr
          // ignore: cast_nullable_to_non_nullable
          : fr as String,
    );
  }
}

extension $NameCopyWith on Name {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfName.copyWith(...)` or `instanceOfName.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$NameCWProxy get copyWith => _$NameCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Name _$NameFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Name', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['ar', 'fr']);
      final val = Name(
        ar: $checkedConvert('ar', (v) => v as String),
        fr: $checkedConvert('fr', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$NameToJson(Name instance) => <String, dynamic>{
  'ar': instance.ar,
  'fr': instance.fr,
};
