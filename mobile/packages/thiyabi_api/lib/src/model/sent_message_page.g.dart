// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sent_message_page.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SentMessagePageCWProxy {
  SentMessagePage items(List<SentMessage> items);

  SentMessagePage nextCursor(String? nextCursor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `SentMessagePage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// SentMessagePage(...).copyWith(id: 12, name: "My name")
  /// ```
  SentMessagePage call({List<SentMessage> items, String? nextCursor});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfSentMessagePage.copyWith(...)` or call `instanceOfSentMessagePage.copyWith.fieldName(value)` for a single field.
class _$SentMessagePageCWProxyImpl implements _$SentMessagePageCWProxy {
  const _$SentMessagePageCWProxyImpl(this._value);

  final SentMessagePage _value;

  @override
  SentMessagePage items(List<SentMessage> items) => call(items: items);

  @override
  SentMessagePage nextCursor(String? nextCursor) =>
      call(nextCursor: nextCursor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `SentMessagePage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// SentMessagePage(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  SentMessagePage call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
  }) {
    return SentMessagePage(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<SentMessage>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
    );
  }
}

extension $SentMessagePageCopyWith on SentMessagePage {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfSentMessagePage.copyWith(...)` or `instanceOfSentMessagePage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SentMessagePageCWProxy get copyWith => _$SentMessagePageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SentMessagePage _$SentMessagePageFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SentMessagePage', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items', 'nextCursor']);
      final val = SentMessagePage(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => SentMessage.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$SentMessagePageToJson(SentMessagePage instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'nextCursor': instance.nextCursor,
    };
