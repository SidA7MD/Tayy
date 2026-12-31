// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_order_row_page.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminOrderRowPageCWProxy {
  AdminOrderRowPage items(List<AdminOrderRow> items);

  AdminOrderRowPage nextCursor(String? nextCursor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminOrderRowPage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminOrderRowPage(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminOrderRowPage call({List<AdminOrderRow> items, String? nextCursor});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminOrderRowPage.copyWith(...)` or call `instanceOfAdminOrderRowPage.copyWith.fieldName(value)` for a single field.
class _$AdminOrderRowPageCWProxyImpl implements _$AdminOrderRowPageCWProxy {
  const _$AdminOrderRowPageCWProxyImpl(this._value);

  final AdminOrderRowPage _value;

  @override
  AdminOrderRowPage items(List<AdminOrderRow> items) => call(items: items);

  @override
  AdminOrderRowPage nextCursor(String? nextCursor) =>
      call(nextCursor: nextCursor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminOrderRowPage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminOrderRowPage(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminOrderRowPage call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
  }) {
    return AdminOrderRowPage(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<AdminOrderRow>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
    );
  }
}

extension $AdminOrderRowPageCopyWith on AdminOrderRowPage {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminOrderRowPage.copyWith(...)` or `instanceOfAdminOrderRowPage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminOrderRowPageCWProxy get copyWith =>
      _$AdminOrderRowPageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminOrderRowPage _$AdminOrderRowPageFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminOrderRowPage', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items', 'nextCursor']);
      final val = AdminOrderRowPage(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => AdminOrderRow.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$AdminOrderRowPageToJson(AdminOrderRowPage instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'nextCursor': instance.nextCursor,
    };
