// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_issue_page.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminIssuePageCWProxy {
  AdminIssuePage items(List<AdminIssue> items);

  AdminIssuePage nextCursor(String? nextCursor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminIssuePage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminIssuePage(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminIssuePage call({List<AdminIssue> items, String? nextCursor});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminIssuePage.copyWith(...)` or call `instanceOfAdminIssuePage.copyWith.fieldName(value)` for a single field.
class _$AdminIssuePageCWProxyImpl implements _$AdminIssuePageCWProxy {
  const _$AdminIssuePageCWProxyImpl(this._value);

  final AdminIssuePage _value;

  @override
  AdminIssuePage items(List<AdminIssue> items) => call(items: items);

  @override
  AdminIssuePage nextCursor(String? nextCursor) => call(nextCursor: nextCursor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminIssuePage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminIssuePage(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminIssuePage call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
  }) {
    return AdminIssuePage(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<AdminIssue>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
    );
  }
}

extension $AdminIssuePageCopyWith on AdminIssuePage {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminIssuePage.copyWith(...)` or `instanceOfAdminIssuePage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminIssuePageCWProxy get copyWith => _$AdminIssuePageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminIssuePage _$AdminIssuePageFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminIssuePage', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items', 'nextCursor']);
      final val = AdminIssuePage(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => AdminIssue.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$AdminIssuePageToJson(AdminIssuePage instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'nextCursor': instance.nextCursor,
    };
