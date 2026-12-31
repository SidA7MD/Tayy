// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'laundry_job.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LaundryJobCWProxy {
  LaundryJob orderId(String orderId);

  LaundryJob code(String code);

  LaundryJob state(LaundryJobStateEnum state);

  LaundryJob bagLetters(List<String> bagLetters);

  LaundryJob separateWhites(bool separateWhites);

  LaundryJob lightStarch(bool lightStarch);

  LaundryJob dueAt(DateTime dueAt);

  LaundryJob pieces(int? pieces);

  LaundryJob amount(int? amount);

  LaundryJob collectionCode(String? collectionCode);

  LaundryJob categories(List<LaundryCategory> categories);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `LaundryJob(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// LaundryJob(...).copyWith(id: 12, name: "My name")
  /// ```
  LaundryJob call({
    String orderId,
    String code,
    LaundryJobStateEnum state,
    List<String> bagLetters,
    bool separateWhites,
    bool lightStarch,
    DateTime dueAt,
    int? pieces,
    int? amount,
    String? collectionCode,
    List<LaundryCategory> categories,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfLaundryJob.copyWith(...)` or call `instanceOfLaundryJob.copyWith.fieldName(value)` for a single field.
class _$LaundryJobCWProxyImpl implements _$LaundryJobCWProxy {
  const _$LaundryJobCWProxyImpl(this._value);

  final LaundryJob _value;

  @override
  LaundryJob orderId(String orderId) => call(orderId: orderId);

  @override
  LaundryJob code(String code) => call(code: code);

  @override
  LaundryJob state(LaundryJobStateEnum state) => call(state: state);

  @override
  LaundryJob bagLetters(List<String> bagLetters) =>
      call(bagLetters: bagLetters);

  @override
  LaundryJob separateWhites(bool separateWhites) =>
      call(separateWhites: separateWhites);

  @override
  LaundryJob lightStarch(bool lightStarch) => call(lightStarch: lightStarch);

  @override
  LaundryJob dueAt(DateTime dueAt) => call(dueAt: dueAt);

  @override
  LaundryJob pieces(int? pieces) => call(pieces: pieces);

  @override
  LaundryJob amount(int? amount) => call(amount: amount);

  @override
  LaundryJob collectionCode(String? collectionCode) =>
      call(collectionCode: collectionCode);

  @override
  LaundryJob categories(List<LaundryCategory> categories) =>
      call(categories: categories);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `LaundryJob(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// LaundryJob(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  LaundryJob call({
    Object? orderId = const $CopyWithPlaceholder(),
    Object? code = const $CopyWithPlaceholder(),
    Object? state = const $CopyWithPlaceholder(),
    Object? bagLetters = const $CopyWithPlaceholder(),
    Object? separateWhites = const $CopyWithPlaceholder(),
    Object? lightStarch = const $CopyWithPlaceholder(),
    Object? dueAt = const $CopyWithPlaceholder(),
    Object? pieces = const $CopyWithPlaceholder(),
    Object? amount = const $CopyWithPlaceholder(),
    Object? collectionCode = const $CopyWithPlaceholder(),
    Object? categories = const $CopyWithPlaceholder(),
  }) {
    return LaundryJob(
      orderId: orderId == const $CopyWithPlaceholder() || orderId == null
          ? _value.orderId
          // ignore: cast_nullable_to_non_nullable
          : orderId as String,
      code: code == const $CopyWithPlaceholder() || code == null
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
      state: state == const $CopyWithPlaceholder() || state == null
          ? _value.state
          // ignore: cast_nullable_to_non_nullable
          : state as LaundryJobStateEnum,
      bagLetters:
          bagLetters == const $CopyWithPlaceholder() || bagLetters == null
          ? _value.bagLetters
          // ignore: cast_nullable_to_non_nullable
          : bagLetters as List<String>,
      separateWhites:
          separateWhites == const $CopyWithPlaceholder() ||
              separateWhites == null
          ? _value.separateWhites
          // ignore: cast_nullable_to_non_nullable
          : separateWhites as bool,
      lightStarch:
          lightStarch == const $CopyWithPlaceholder() || lightStarch == null
          ? _value.lightStarch
          // ignore: cast_nullable_to_non_nullable
          : lightStarch as bool,
      dueAt: dueAt == const $CopyWithPlaceholder() || dueAt == null
          ? _value.dueAt
          // ignore: cast_nullable_to_non_nullable
          : dueAt as DateTime,
      pieces: pieces == const $CopyWithPlaceholder()
          ? _value.pieces
          // ignore: cast_nullable_to_non_nullable
          : pieces as int?,
      amount: amount == const $CopyWithPlaceholder()
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as int?,
      collectionCode: collectionCode == const $CopyWithPlaceholder()
          ? _value.collectionCode
          // ignore: cast_nullable_to_non_nullable
          : collectionCode as String?,
      categories:
          categories == const $CopyWithPlaceholder() || categories == null
          ? _value.categories
          // ignore: cast_nullable_to_non_nullable
          : categories as List<LaundryCategory>,
    );
  }
}

extension $LaundryJobCopyWith on LaundryJob {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfLaundryJob.copyWith(...)` or `instanceOfLaundryJob.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LaundryJobCWProxy get copyWith => _$LaundryJobCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LaundryJob _$LaundryJobFromJson(Map<String, dynamic> json) =>
    $checkedCreate('LaundryJob', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'orderId',
          'code',
          'state',
          'bagLetters',
          'separateWhites',
          'lightStarch',
          'dueAt',
          'pieces',
          'amount',
          'collectionCode',
          'categories',
        ],
      );
      final val = LaundryJob(
        orderId: $checkedConvert('orderId', (v) => v as String),
        code: $checkedConvert('code', (v) => v as String),
        state: $checkedConvert(
          'state',
          (v) => $enumDecode(
            _$LaundryJobStateEnumEnumMap,
            v,
            unknownValue: LaundryJobStateEnum.unknownDefaultOpenApi,
          ),
        ),
        bagLetters: $checkedConvert(
          'bagLetters',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
        separateWhites: $checkedConvert('separateWhites', (v) => v as bool),
        lightStarch: $checkedConvert('lightStarch', (v) => v as bool),
        dueAt: $checkedConvert('dueAt', (v) => DateTime.parse(v as String)),
        pieces: $checkedConvert('pieces', (v) => (v as num?)?.toInt()),
        amount: $checkedConvert('amount', (v) => (v as num?)?.toInt()),
        collectionCode: $checkedConvert('collectionCode', (v) => v as String?),
        categories: $checkedConvert(
          'categories',
          (v) => (v as List<dynamic>)
              .map((e) => LaundryCategory.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$LaundryJobToJson(LaundryJob instance) =>
    <String, dynamic>{
      'orderId': instance.orderId,
      'code': instance.code,
      'state': _$LaundryJobStateEnumEnumMap[instance.state]!,
      'bagLetters': instance.bagLetters,
      'separateWhites': instance.separateWhites,
      'lightStarch': instance.lightStarch,
      'dueAt': instance.dueAt.toIso8601String(),
      'pieces': instance.pieces,
      'amount': instance.amount,
      'collectionCode': instance.collectionCode,
      'categories': instance.categories.map((e) => e.toJson()).toList(),
    };

const _$LaundryJobStateEnumEnumMap = {
  LaundryJobStateEnum.incoming: 'incoming',
  LaundryJobStateEnum.toCount: 'to_count',
  LaundryJobStateEnum.washing: 'washing',
  LaundryJobStateEnum.ready: 'ready',
  LaundryJobStateEnum.collected: 'collected',
  LaundryJobStateEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
