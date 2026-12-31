// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'otp_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$OtpRequestCWProxy {
  OtpRequest phone(String phone);

  OtpRequest purpose(OtpRequestPurposeEnum purpose);

  OtpRequest channel(OtpRequestChannelEnum? channel);

  OtpRequest smsHash(String? smsHash);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `OtpRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// OtpRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  OtpRequest call({
    String phone,
    OtpRequestPurposeEnum purpose,
    OtpRequestChannelEnum? channel,
    String? smsHash,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfOtpRequest.copyWith(...)` or call `instanceOfOtpRequest.copyWith.fieldName(value)` for a single field.
class _$OtpRequestCWProxyImpl implements _$OtpRequestCWProxy {
  const _$OtpRequestCWProxyImpl(this._value);

  final OtpRequest _value;

  @override
  OtpRequest phone(String phone) => call(phone: phone);

  @override
  OtpRequest purpose(OtpRequestPurposeEnum purpose) => call(purpose: purpose);

  @override
  OtpRequest channel(OtpRequestChannelEnum? channel) => call(channel: channel);

  @override
  OtpRequest smsHash(String? smsHash) => call(smsHash: smsHash);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `OtpRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// OtpRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  OtpRequest call({
    Object? phone = const $CopyWithPlaceholder(),
    Object? purpose = const $CopyWithPlaceholder(),
    Object? channel = const $CopyWithPlaceholder(),
    Object? smsHash = const $CopyWithPlaceholder(),
  }) {
    return OtpRequest(
      phone: phone == const $CopyWithPlaceholder() || phone == null
          ? _value.phone
          // ignore: cast_nullable_to_non_nullable
          : phone as String,
      purpose: purpose == const $CopyWithPlaceholder() || purpose == null
          ? _value.purpose
          // ignore: cast_nullable_to_non_nullable
          : purpose as OtpRequestPurposeEnum,
      channel: channel == const $CopyWithPlaceholder()
          ? _value.channel
          // ignore: cast_nullable_to_non_nullable
          : channel as OtpRequestChannelEnum?,
      smsHash: smsHash == const $CopyWithPlaceholder()
          ? _value.smsHash
          // ignore: cast_nullable_to_non_nullable
          : smsHash as String?,
    );
  }
}

extension $OtpRequestCopyWith on OtpRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfOtpRequest.copyWith(...)` or `instanceOfOtpRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$OtpRequestCWProxy get copyWith => _$OtpRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OtpRequest _$OtpRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('OtpRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['phone', 'purpose']);
      final val = OtpRequest(
        phone: $checkedConvert('phone', (v) => v as String),
        purpose: $checkedConvert(
          'purpose',
          (v) => $enumDecode(
            _$OtpRequestPurposeEnumEnumMap,
            v,
            unknownValue: OtpRequestPurposeEnum.unknownDefaultOpenApi,
          ),
        ),
        channel: $checkedConvert(
          'channel',
          (v) => $enumDecodeNullable(
            _$OtpRequestChannelEnumEnumMap,
            v,
            unknownValue: OtpRequestChannelEnum.unknownDefaultOpenApi,
          ),
        ),
        smsHash: $checkedConvert('smsHash', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$OtpRequestToJson(OtpRequest instance) =>
    <String, dynamic>{
      'phone': instance.phone,
      'purpose': _$OtpRequestPurposeEnumEnumMap[instance.purpose]!,
      'channel': ?_$OtpRequestChannelEnumEnumMap[instance.channel],
      'smsHash': ?instance.smsHash,
    };

const _$OtpRequestPurposeEnumEnumMap = {
  OtpRequestPurposeEnum.login: 'login',
  OtpRequestPurposeEnum.signup: 'signup',
  OtpRequestPurposeEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$OtpRequestChannelEnumEnumMap = {
  OtpRequestChannelEnum.whatsapp: 'whatsapp',
  OtpRequestChannelEnum.sms: 'sms',
  OtpRequestChannelEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
