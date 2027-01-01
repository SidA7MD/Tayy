// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_customer_page.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminCustomerPageCWProxy {
  AdminCustomerPage items(List<AdminCustomer> items);

  AdminCustomerPage nextCursor(String? nextCursor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminCustomerPage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminCustomerPage(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminCustomerPage call({List<AdminCustomer> items, String? nextCursor});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminCustomerPage.copyWith(...)` or call `instanceOfAdminCustomerPage.copyWith.fieldName(value)` for a single field.
class _$AdminCustomerPageCWProxyImpl implements _$AdminCustomerPageCWProxy {
  const _$AdminCustomerPageCWProxyImpl(this._value);

  final AdminCustomerPage _value;

  @override
  AdminCustomerPage items(List<AdminCustomer> items) => call(items: items);

  @override
  AdminCustomerPage nextCursor(String? nextCursor) =>
      call(nextCursor: nextCursor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminCustomerPage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminCustomerPage(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminCustomerPage call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
  }) {
    return AdminCustomerPage(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<AdminCustomer>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
    );
  }
}

extension $AdminCustomerPageCopyWith on AdminCustomerPage {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminCustomerPage.copyWith(...)` or `instanceOfAdminCustomerPage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminCustomerPageCWProxy get copyWith =>
      _$AdminCustomerPageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminCustomerPage _$AdminCustomerPageFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminCustomerPage', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items', 'nextCursor']);
      final val = AdminCustomerPage(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => AdminCustomer.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$AdminCustomerPageToJson(AdminCustomerPage instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'nextCursor': instance.nextCursor,
    };
