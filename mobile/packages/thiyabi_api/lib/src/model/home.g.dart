// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$HomeCWProxy {
  Home firstName(String firstName);

  Home defaultAddress(Address? defaultAddress);

  Home nextSlot(Slot? nextSlot);

  Home categories(List<Category> categories);

  Home activeOrders(List<OrderSummary> activeOrders);

  Home unreadNotifications(int unreadNotifications);

  Home booking(BookingState booking);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Home(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Home(...).copyWith(id: 12, name: "My name")
  /// ```
  Home call({
    String firstName,
    Address? defaultAddress,
    Slot? nextSlot,
    List<Category> categories,
    List<OrderSummary> activeOrders,
    int unreadNotifications,
    BookingState booking,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfHome.copyWith(...)` or call `instanceOfHome.copyWith.fieldName(value)` for a single field.
class _$HomeCWProxyImpl implements _$HomeCWProxy {
  const _$HomeCWProxyImpl(this._value);

  final Home _value;

  @override
  Home firstName(String firstName) => call(firstName: firstName);

  @override
  Home defaultAddress(Address? defaultAddress) =>
      call(defaultAddress: defaultAddress);

  @override
  Home nextSlot(Slot? nextSlot) => call(nextSlot: nextSlot);

  @override
  Home categories(List<Category> categories) => call(categories: categories);

  @override
  Home activeOrders(List<OrderSummary> activeOrders) =>
      call(activeOrders: activeOrders);

  @override
  Home unreadNotifications(int unreadNotifications) =>
      call(unreadNotifications: unreadNotifications);

  @override
  Home booking(BookingState booking) => call(booking: booking);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Home(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Home(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  Home call({
    Object? firstName = const $CopyWithPlaceholder(),
    Object? defaultAddress = const $CopyWithPlaceholder(),
    Object? nextSlot = const $CopyWithPlaceholder(),
    Object? categories = const $CopyWithPlaceholder(),
    Object? activeOrders = const $CopyWithPlaceholder(),
    Object? unreadNotifications = const $CopyWithPlaceholder(),
    Object? booking = const $CopyWithPlaceholder(),
  }) {
    return Home(
      firstName: firstName == const $CopyWithPlaceholder() || firstName == null
          ? _value.firstName
          // ignore: cast_nullable_to_non_nullable
          : firstName as String,
      defaultAddress: defaultAddress == const $CopyWithPlaceholder()
          ? _value.defaultAddress
          // ignore: cast_nullable_to_non_nullable
          : defaultAddress as Address?,
      nextSlot: nextSlot == const $CopyWithPlaceholder()
          ? _value.nextSlot
          // ignore: cast_nullable_to_non_nullable
          : nextSlot as Slot?,
      categories:
          categories == const $CopyWithPlaceholder() || categories == null
          ? _value.categories
          // ignore: cast_nullable_to_non_nullable
          : categories as List<Category>,
      activeOrders:
          activeOrders == const $CopyWithPlaceholder() || activeOrders == null
          ? _value.activeOrders
          // ignore: cast_nullable_to_non_nullable
          : activeOrders as List<OrderSummary>,
      unreadNotifications:
          unreadNotifications == const $CopyWithPlaceholder() ||
              unreadNotifications == null
          ? _value.unreadNotifications
          // ignore: cast_nullable_to_non_nullable
          : unreadNotifications as int,
      booking: booking == const $CopyWithPlaceholder() || booking == null
          ? _value.booking
          // ignore: cast_nullable_to_non_nullable
          : booking as BookingState,
    );
  }
}

extension $HomeCopyWith on Home {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfHome.copyWith(...)` or `instanceOfHome.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$HomeCWProxy get copyWith => _$HomeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Home _$HomeFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Home', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'firstName',
          'defaultAddress',
          'nextSlot',
          'categories',
          'activeOrders',
          'unreadNotifications',
          'booking',
        ],
      );
      final val = Home(
        firstName: $checkedConvert('firstName', (v) => v as String),
        defaultAddress: $checkedConvert(
          'defaultAddress',
          (v) => v == null ? null : Address.fromJson(v as Map<String, dynamic>),
        ),
        nextSlot: $checkedConvert(
          'nextSlot',
          (v) => v == null ? null : Slot.fromJson(v as Map<String, dynamic>),
        ),
        categories: $checkedConvert(
          'categories',
          (v) => (v as List<dynamic>)
              .map((e) => Category.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        activeOrders: $checkedConvert(
          'activeOrders',
          (v) => (v as List<dynamic>)
              .map((e) => OrderSummary.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        unreadNotifications: $checkedConvert(
          'unreadNotifications',
          (v) => (v as num).toInt(),
        ),
        booking: $checkedConvert(
          'booking',
          (v) => BookingState.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$HomeToJson(Home instance) => <String, dynamic>{
  'firstName': instance.firstName,
  'defaultAddress': instance.defaultAddress?.toJson(),
  'nextSlot': instance.nextSlot?.toJson(),
  'categories': instance.categories.map((e) => e.toJson()).toList(),
  'activeOrders': instance.activeOrders.map((e) => e.toJson()).toList(),
  'unreadNotifications': instance.unreadNotifications,
  'booking': instance.booking.toJson(),
};
