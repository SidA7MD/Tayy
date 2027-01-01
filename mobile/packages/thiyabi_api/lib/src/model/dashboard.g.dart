// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dashboard.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DashboardCWProxy {
  Dashboard day(DateTime day);

  Dashboard ordersToday(int ordersToday);

  Dashboard byStatus(Map<String, Object> byStatus);

  Dashboard late_(int late_);

  Dashboard openIssues(int openIssues);

  Dashboard revenue(int revenue);

  Dashboard laundryCost(int laundryCost);

  Dashboard margin(int margin);

  Dashboard cashWithDrivers(int cashWithDrivers);

  Dashboard laundries(List<LaundryLoad> laundries);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Dashboard(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Dashboard(...).copyWith(id: 12, name: "My name")
  /// ```
  Dashboard call({
    DateTime day,
    int ordersToday,
    Map<String, Object> byStatus,
    int late_,
    int openIssues,
    int revenue,
    int laundryCost,
    int margin,
    int cashWithDrivers,
    List<LaundryLoad> laundries,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfDashboard.copyWith(...)` or call `instanceOfDashboard.copyWith.fieldName(value)` for a single field.
class _$DashboardCWProxyImpl implements _$DashboardCWProxy {
  const _$DashboardCWProxyImpl(this._value);

  final Dashboard _value;

  @override
  Dashboard day(DateTime day) => call(day: day);

  @override
  Dashboard ordersToday(int ordersToday) => call(ordersToday: ordersToday);

  @override
  Dashboard byStatus(Map<String, Object> byStatus) => call(byStatus: byStatus);

  @override
  Dashboard late_(int late_) => call(late_: late_);

  @override
  Dashboard openIssues(int openIssues) => call(openIssues: openIssues);

  @override
  Dashboard revenue(int revenue) => call(revenue: revenue);

  @override
  Dashboard laundryCost(int laundryCost) => call(laundryCost: laundryCost);

  @override
  Dashboard margin(int margin) => call(margin: margin);

  @override
  Dashboard cashWithDrivers(int cashWithDrivers) =>
      call(cashWithDrivers: cashWithDrivers);

  @override
  Dashboard laundries(List<LaundryLoad> laundries) =>
      call(laundries: laundries);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Dashboard(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Dashboard(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  Dashboard call({
    Object? day = const $CopyWithPlaceholder(),
    Object? ordersToday = const $CopyWithPlaceholder(),
    Object? byStatus = const $CopyWithPlaceholder(),
    Object? late_ = const $CopyWithPlaceholder(),
    Object? openIssues = const $CopyWithPlaceholder(),
    Object? revenue = const $CopyWithPlaceholder(),
    Object? laundryCost = const $CopyWithPlaceholder(),
    Object? margin = const $CopyWithPlaceholder(),
    Object? cashWithDrivers = const $CopyWithPlaceholder(),
    Object? laundries = const $CopyWithPlaceholder(),
  }) {
    return Dashboard(
      day: day == const $CopyWithPlaceholder() || day == null
          ? _value.day
          // ignore: cast_nullable_to_non_nullable
          : day as DateTime,
      ordersToday:
          ordersToday == const $CopyWithPlaceholder() || ordersToday == null
          ? _value.ordersToday
          // ignore: cast_nullable_to_non_nullable
          : ordersToday as int,
      byStatus: byStatus == const $CopyWithPlaceholder() || byStatus == null
          ? _value.byStatus
          // ignore: cast_nullable_to_non_nullable
          : byStatus as Map<String, Object>,
      late_: late_ == const $CopyWithPlaceholder() || late_ == null
          ? _value.late_
          // ignore: cast_nullable_to_non_nullable
          : late_ as int,
      openIssues:
          openIssues == const $CopyWithPlaceholder() || openIssues == null
          ? _value.openIssues
          // ignore: cast_nullable_to_non_nullable
          : openIssues as int,
      revenue: revenue == const $CopyWithPlaceholder() || revenue == null
          ? _value.revenue
          // ignore: cast_nullable_to_non_nullable
          : revenue as int,
      laundryCost:
          laundryCost == const $CopyWithPlaceholder() || laundryCost == null
          ? _value.laundryCost
          // ignore: cast_nullable_to_non_nullable
          : laundryCost as int,
      margin: margin == const $CopyWithPlaceholder() || margin == null
          ? _value.margin
          // ignore: cast_nullable_to_non_nullable
          : margin as int,
      cashWithDrivers:
          cashWithDrivers == const $CopyWithPlaceholder() ||
              cashWithDrivers == null
          ? _value.cashWithDrivers
          // ignore: cast_nullable_to_non_nullable
          : cashWithDrivers as int,
      laundries: laundries == const $CopyWithPlaceholder() || laundries == null
          ? _value.laundries
          // ignore: cast_nullable_to_non_nullable
          : laundries as List<LaundryLoad>,
    );
  }
}

extension $DashboardCopyWith on Dashboard {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfDashboard.copyWith(...)` or `instanceOfDashboard.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DashboardCWProxy get copyWith => _$DashboardCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Dashboard _$DashboardFromJson(Map<String, dynamic> json) => $checkedCreate(
  'Dashboard',
  json,
  ($checkedConvert) {
    $checkKeys(
      json,
      requiredKeys: const [
        'day',
        'ordersToday',
        'byStatus',
        'late',
        'openIssues',
        'revenue',
        'laundryCost',
        'margin',
        'cashWithDrivers',
        'laundries',
      ],
    );
    final val = Dashboard(
      day: $checkedConvert('day', (v) => DateTime.parse(v as String)),
      ordersToday: $checkedConvert('ordersToday', (v) => (v as num).toInt()),
      byStatus: $checkedConvert(
        'byStatus',
        (v) =>
            (v as Map<String, dynamic>).map((k, e) => MapEntry(k, e as Object)),
      ),
      late_: $checkedConvert('late', (v) => (v as num).toInt()),
      openIssues: $checkedConvert('openIssues', (v) => (v as num).toInt()),
      revenue: $checkedConvert('revenue', (v) => (v as num).toInt()),
      laundryCost: $checkedConvert('laundryCost', (v) => (v as num).toInt()),
      margin: $checkedConvert('margin', (v) => (v as num).toInt()),
      cashWithDrivers: $checkedConvert(
        'cashWithDrivers',
        (v) => (v as num).toInt(),
      ),
      laundries: $checkedConvert(
        'laundries',
        (v) => (v as List<dynamic>)
            .map((e) => LaundryLoad.fromJson(e as Map<String, dynamic>))
            .toList(),
      ),
    );
    return val;
  },
  fieldKeyMap: const {'late_': 'late'},
);

Map<String, dynamic> _$DashboardToJson(Dashboard instance) => <String, dynamic>{
  'day': instance.day.toIso8601String(),
  'ordersToday': instance.ordersToday,
  'byStatus': instance.byStatus,
  'late': instance.late_,
  'openIssues': instance.openIssues,
  'revenue': instance.revenue,
  'laundryCost': instance.laundryCost,
  'margin': instance.margin,
  'cashWithDrivers': instance.cashWithDrivers,
  'laundries': instance.laundries.map((e) => e.toJson()).toList(),
};
