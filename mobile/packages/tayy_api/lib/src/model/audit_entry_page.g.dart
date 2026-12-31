// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audit_entry_page.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AuditEntryPageCWProxy {
  AuditEntryPage items(List<AuditEntry> items);

  AuditEntryPage nextCursor(String? nextCursor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AuditEntryPage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AuditEntryPage(...).copyWith(id: 12, name: "My name")
  /// ```
  AuditEntryPage call({List<AuditEntry> items, String? nextCursor});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAuditEntryPage.copyWith(...)` or call `instanceOfAuditEntryPage.copyWith.fieldName(value)` for a single field.
class _$AuditEntryPageCWProxyImpl implements _$AuditEntryPageCWProxy {
  const _$AuditEntryPageCWProxyImpl(this._value);

  final AuditEntryPage _value;

  @override
  AuditEntryPage items(List<AuditEntry> items) => call(items: items);

  @override
  AuditEntryPage nextCursor(String? nextCursor) => call(nextCursor: nextCursor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AuditEntryPage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AuditEntryPage(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AuditEntryPage call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
  }) {
    return AuditEntryPage(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<AuditEntry>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
    );
  }
}

extension $AuditEntryPageCopyWith on AuditEntryPage {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAuditEntryPage.copyWith(...)` or `instanceOfAuditEntryPage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AuditEntryPageCWProxy get copyWith => _$AuditEntryPageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuditEntryPage _$AuditEntryPageFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AuditEntryPage', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items', 'nextCursor']);
      final val = AuditEntryPage(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => AuditEntry.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$AuditEntryPageToJson(AuditEntryPage instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'nextCursor': instance.nextCursor,
    };
