// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'booking_state.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$BookingStateCWProxy {
  BookingState state(BookingStateStateEnum state);

  BookingState closesAt(DateTime? closesAt);

  BookingState opensAt(DateTime? opensAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `BookingState(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// BookingState(...).copyWith(id: 12, name: "My name")
  /// ```
  BookingState call({
    BookingStateStateEnum state,
    DateTime? closesAt,
    DateTime? opensAt,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfBookingState.copyWith(...)` or call `instanceOfBookingState.copyWith.fieldName(value)` for a single field.
class _$BookingStateCWProxyImpl implements _$BookingStateCWProxy {
  const _$BookingStateCWProxyImpl(this._value);

  final BookingState _value;

  @override
  BookingState state(BookingStateStateEnum state) => call(state: state);

  @override
  BookingState closesAt(DateTime? closesAt) => call(closesAt: closesAt);

  @override
  BookingState opensAt(DateTime? opensAt) => call(opensAt: opensAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `BookingState(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// BookingState(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  BookingState call({
    Object? state = const $CopyWithPlaceholder(),
    Object? closesAt = const $CopyWithPlaceholder(),
    Object? opensAt = const $CopyWithPlaceholder(),
  }) {
    return BookingState(
      state: state == const $CopyWithPlaceholder() || state == null
          ? _value.state
          // ignore: cast_nullable_to_non_nullable
          : state as BookingStateStateEnum,
      closesAt: closesAt == const $CopyWithPlaceholder()
          ? _value.closesAt
          // ignore: cast_nullable_to_non_nullable
          : closesAt as DateTime?,
      opensAt: opensAt == const $CopyWithPlaceholder()
          ? _value.opensAt
          // ignore: cast_nullable_to_non_nullable
          : opensAt as DateTime?,
    );
  }
}

extension $BookingStateCopyWith on BookingState {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfBookingState.copyWith(...)` or `instanceOfBookingState.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$BookingStateCWProxy get copyWith => _$BookingStateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BookingState _$BookingStateFromJson(Map<String, dynamic> json) =>
    $checkedCreate('BookingState', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['state', 'closesAt', 'opensAt']);
      final val = BookingState(
        state: $checkedConvert(
          'state',
          (v) => $enumDecode(
            _$BookingStateStateEnumEnumMap,
            v,
            unknownValue: BookingStateStateEnum.unknownDefaultOpenApi,
          ),
        ),
        closesAt: $checkedConvert(
          'closesAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        opensAt: $checkedConvert(
          'opensAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$BookingStateToJson(BookingState instance) =>
    <String, dynamic>{
      'state': _$BookingStateStateEnumEnumMap[instance.state]!,
      'closesAt': instance.closesAt?.toIso8601String(),
      'opensAt': instance.opensAt?.toIso8601String(),
    };

const _$BookingStateStateEnumEnumMap = {
  BookingStateStateEnum.open: 'open',
  BookingStateStateEnum.full: 'full',
  BookingStateStateEnum.closed: 'closed',
  BookingStateStateEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
