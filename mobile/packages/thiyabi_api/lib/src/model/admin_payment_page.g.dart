// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_payment_page.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminPaymentPageCWProxy {
  AdminPaymentPage items(List<AdminPayment> items);

  AdminPaymentPage nextCursor(String? nextCursor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminPaymentPage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminPaymentPage(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminPaymentPage call({List<AdminPayment> items, String? nextCursor});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminPaymentPage.copyWith(...)` or call `instanceOfAdminPaymentPage.copyWith.fieldName(value)` for a single field.
class _$AdminPaymentPageCWProxyImpl implements _$AdminPaymentPageCWProxy {
  const _$AdminPaymentPageCWProxyImpl(this._value);

  final AdminPaymentPage _value;

  @override
  AdminPaymentPage items(List<AdminPayment> items) => call(items: items);

  @override
  AdminPaymentPage nextCursor(String? nextCursor) =>
      call(nextCursor: nextCursor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminPaymentPage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminPaymentPage(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminPaymentPage call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
  }) {
    return AdminPaymentPage(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<AdminPayment>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
    );
  }
}

extension $AdminPaymentPageCopyWith on AdminPaymentPage {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminPaymentPage.copyWith(...)` or `instanceOfAdminPaymentPage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminPaymentPageCWProxy get copyWith => _$AdminPaymentPageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminPaymentPage _$AdminPaymentPageFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminPaymentPage', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items', 'nextCursor']);
      final val = AdminPaymentPage(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => AdminPayment.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$AdminPaymentPageToJson(AdminPaymentPage instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'nextCursor': instance.nextCursor,
    };
