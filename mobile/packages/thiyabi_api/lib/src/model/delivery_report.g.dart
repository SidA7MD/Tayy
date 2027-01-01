// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'delivery_report.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DeliveryReportCWProxy {
  DeliveryReport messageId(String messageId);

  DeliveryReport status(String status);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `DeliveryReport(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// DeliveryReport(...).copyWith(id: 12, name: "My name")
  /// ```
  DeliveryReport call({String messageId, String status});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfDeliveryReport.copyWith(...)` or call `instanceOfDeliveryReport.copyWith.fieldName(value)` for a single field.
class _$DeliveryReportCWProxyImpl implements _$DeliveryReportCWProxy {
  const _$DeliveryReportCWProxyImpl(this._value);

  final DeliveryReport _value;

  @override
  DeliveryReport messageId(String messageId) => call(messageId: messageId);

  @override
  DeliveryReport status(String status) => call(status: status);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `DeliveryReport(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// DeliveryReport(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  DeliveryReport call({
    Object? messageId = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
  }) {
    return DeliveryReport(
      messageId: messageId == const $CopyWithPlaceholder() || messageId == null
          ? _value.messageId
          // ignore: cast_nullable_to_non_nullable
          : messageId as String,
      status: status == const $CopyWithPlaceholder() || status == null
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as String,
    );
  }
}

extension $DeliveryReportCopyWith on DeliveryReport {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfDeliveryReport.copyWith(...)` or `instanceOfDeliveryReport.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DeliveryReportCWProxy get copyWith => _$DeliveryReportCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DeliveryReport _$DeliveryReportFromJson(Map<String, dynamic> json) =>
    $checkedCreate('DeliveryReport', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['messageId', 'status']);
      final val = DeliveryReport(
        messageId: $checkedConvert('messageId', (v) => v as String),
        status: $checkedConvert('status', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$DeliveryReportToJson(DeliveryReport instance) =>
    <String, dynamic>{
      'messageId': instance.messageId,
      'status': instance.status,
    };
