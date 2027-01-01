// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sent_message.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SentMessageCWProxy {
  SentMessage id(String id);

  SentMessage title(Name title);

  SentMessage sentAt(DateTime? sentAt);

  SentMessage recipients(int recipients);

  SentMessage delivered(int delivered);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `SentMessage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// SentMessage(...).copyWith(id: 12, name: "My name")
  /// ```
  SentMessage call({
    String id,
    Name title,
    DateTime? sentAt,
    int recipients,
    int delivered,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfSentMessage.copyWith(...)` or call `instanceOfSentMessage.copyWith.fieldName(value)` for a single field.
class _$SentMessageCWProxyImpl implements _$SentMessageCWProxy {
  const _$SentMessageCWProxyImpl(this._value);

  final SentMessage _value;

  @override
  SentMessage id(String id) => call(id: id);

  @override
  SentMessage title(Name title) => call(title: title);

  @override
  SentMessage sentAt(DateTime? sentAt) => call(sentAt: sentAt);

  @override
  SentMessage recipients(int recipients) => call(recipients: recipients);

  @override
  SentMessage delivered(int delivered) => call(delivered: delivered);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `SentMessage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// SentMessage(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  SentMessage call({
    Object? id = const $CopyWithPlaceholder(),
    Object? title = const $CopyWithPlaceholder(),
    Object? sentAt = const $CopyWithPlaceholder(),
    Object? recipients = const $CopyWithPlaceholder(),
    Object? delivered = const $CopyWithPlaceholder(),
  }) {
    return SentMessage(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      title: title == const $CopyWithPlaceholder() || title == null
          ? _value.title
          // ignore: cast_nullable_to_non_nullable
          : title as Name,
      sentAt: sentAt == const $CopyWithPlaceholder()
          ? _value.sentAt
          // ignore: cast_nullable_to_non_nullable
          : sentAt as DateTime?,
      recipients:
          recipients == const $CopyWithPlaceholder() || recipients == null
          ? _value.recipients
          // ignore: cast_nullable_to_non_nullable
          : recipients as int,
      delivered: delivered == const $CopyWithPlaceholder() || delivered == null
          ? _value.delivered
          // ignore: cast_nullable_to_non_nullable
          : delivered as int,
    );
  }
}

extension $SentMessageCopyWith on SentMessage {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfSentMessage.copyWith(...)` or `instanceOfSentMessage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SentMessageCWProxy get copyWith => _$SentMessageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SentMessage _$SentMessageFromJson(Map<String, dynamic> json) => $checkedCreate(
  'SentMessage',
  json,
  ($checkedConvert) {
    $checkKeys(
      json,
      requiredKeys: const ['id', 'title', 'sentAt', 'recipients', 'delivered'],
    );
    final val = SentMessage(
      id: $checkedConvert('id', (v) => v as String),
      title: $checkedConvert(
        'title',
        (v) => Name.fromJson(v as Map<String, dynamic>),
      ),
      sentAt: $checkedConvert(
        'sentAt',
        (v) => v == null ? null : DateTime.parse(v as String),
      ),
      recipients: $checkedConvert('recipients', (v) => (v as num).toInt()),
      delivered: $checkedConvert('delivered', (v) => (v as num).toInt()),
    );
    return val;
  },
);

Map<String, dynamic> _$SentMessageToJson(SentMessage instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title.toJson(),
      'sentAt': instance.sentAt?.toIso8601String(),
      'recipients': instance.recipients,
      'delivered': instance.delivered,
    };
