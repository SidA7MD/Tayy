// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'refresh.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RefreshCWProxy {
  Refresh refreshToken(String refreshToken);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Refresh(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Refresh(...).copyWith(id: 12, name: "My name")
  /// ```
  Refresh call({String refreshToken});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfRefresh.copyWith(...)` or call `instanceOfRefresh.copyWith.fieldName(value)` for a single field.
class _$RefreshCWProxyImpl implements _$RefreshCWProxy {
  const _$RefreshCWProxyImpl(this._value);

  final Refresh _value;

  @override
  Refresh refreshToken(String refreshToken) => call(refreshToken: refreshToken);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Refresh(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Refresh(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  Refresh call({Object? refreshToken = const $CopyWithPlaceholder()}) {
    return Refresh(
      refreshToken:
          refreshToken == const $CopyWithPlaceholder() || refreshToken == null
          ? _value.refreshToken
          // ignore: cast_nullable_to_non_nullable
          : refreshToken as String,
    );
  }
}

extension $RefreshCopyWith on Refresh {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfRefresh.copyWith(...)` or `instanceOfRefresh.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RefreshCWProxy get copyWith => _$RefreshCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Refresh _$RefreshFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Refresh', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['refreshToken']);
      final val = Refresh(
        refreshToken: $checkedConvert('refreshToken', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$RefreshToJson(Refresh instance) => <String, dynamic>{
  'refreshToken': instance.refreshToken,
};
