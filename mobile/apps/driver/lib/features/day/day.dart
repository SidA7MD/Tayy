import 'package:thiyabi_api/thiyabi_api.dart';
import 'package:thiyabi_core/thiyabi_core.dart';

/// What a stop is for, spelled as the contract spells it.
abstract final class StopKind {
  static const pickup = 'pickup';
  static const dropoff = 'laundry_dropoff';
  static const collect = 'laundry_collect';
  static const delivery = 'delivery';
}

const _otherSide = {
  StopKind.pickup: StopKind.dropoff,
  StopKind.dropoff: StopKind.pickup,
  StopKind.collect: StopKind.delivery,
  StopKind.delivery: StopKind.collect,
};

/// How far a stop is. An action never moves it back.
const _steps = ['pending', 'en_route', 'arrived', 'handed_over', 'done'];

/// One stop, with everything needed at the door, so that it also opens without network.
class DayStop {
  const DayStop({
    required this.id,
    required this.kind,
    required this.status,
    required this.title,
    required this.orderCode,
    required this.bags,
    this.orderId,
    this.zone,
    this.from,
    this.to,
    this.phone,
    this.line,
    this.note,
    this.lat,
    this.lng,
    this.letters = const [],
    this.pieces,
    this.laundryDueAt,
    this.amountDue,
    this.arrivedAt,
    this.calls = 0,
  });

  final String id;
  final String kind;
  final String status;
  final String title;
  final String orderCode;
  final int bags;

  /// Null until the details are loaded: the stop is listed, and cannot be worked on yet.
  final String? orderId;
  final Name? zone;
  final DateTime? from;
  final DateTime? to;
  final String? phone;
  final String? line;
  final String? note;
  final double? lat;
  final double? lng;

  /// The seals. Empty before the pickup.
  final List<String> letters;
  final int? pieces;
  final DateTime? laundryDueAt;
  final int? amountDue;

  /// On this phone only: how long the driver has waited, and how often he called.
  final DateTime? arrivedAt;
  final int calls;

  bool get isOpen => const {'pending', 'en_route', 'arrived'}.contains(status);
  bool get isDone => status == 'done' || status == 'handed_over';
  bool get atLaundry => kind == StopKind.dropoff || kind == StopKind.collect;
  bool get hasDetails => orderId != null;

  DayStop copyWith({
    String? status,
    String? title,
    List<String>? letters,
    int? bags,
    DateTime? arrivedAt,
    int? calls,
  }) => DayStop(
    id: id,
    kind: kind,
    status: status ?? this.status,
    title: title ?? this.title,
    orderCode: orderCode,
    bags: bags ?? this.bags,
    orderId: orderId,
    zone: zone,
    from: from,
    to: to,
    phone: phone,
    line: line,
    note: note,
    lat: lat,
    lng: lng,
    letters: letters ?? this.letters,
    pieces: pieces,
    laundryDueAt: laundryDueAt,
    amountDue: amountDue,
    arrivedAt: arrivedAt ?? this.arrivedAt,
    calls: calls ?? this.calls,
  );

  /// The same stop with what is needed at the door.
  DayStop withDetails(Stop details) => DayStop(
    id: id,
    kind: kind,
    status: status,
    title: details.contact.name,
    orderCode: orderCode,
    bags: bags,
    orderId: details.orderId,
    zone: zone,
    from: from,
    to: to,
    phone: details.contact.phone,
    line: details.line,
    note: details.note,
    lat: details.location.lat.toDouble(),
    lng: details.location.lng.toDouble(),
    letters: details.bagLetters,
    pieces: details.pieces,
    laundryDueAt: details.laundryDueAt,
    amountDue: details.amountDue,
    arrivedAt: arrivedAt,
    calls: calls,
  );

  /// Moves the stop on, or leaves it where it is when it is already further.
  DayStop reach(String next) {
    final from = _steps.indexOf(status);
    return from < 0 || from >= _steps.indexOf(next)
        ? this
        : copyWith(status: next);
  }

  factory DayStop.of(StopSummary summary, Stop? details, {DayStop? before}) =>
      DayStop(
        id: summary.id,
        kind: summary.type.value,
        status: summary.status.value,
        title: details?.contact.name ?? summary.title,
        orderCode: summary.orderCode,
        bags: summary.bags,
        orderId: details?.orderId,
        zone: summary.zone,
        from: summary.from,
        to: summary.to,
        phone: details?.contact.phone,
        line: details?.line,
        note: details?.note,
        lat: details?.location.lat.toDouble(),
        lng: details?.location.lng.toDouble(),
        letters: details?.bagLetters ?? const [],
        pieces: details?.pieces,
        laundryDueAt: details?.laundryDueAt,
        amountDue: details?.amountDue,
        arrivedAt: before?.arrivedAt,
        calls: before?.calls ?? 0,
      );

  Map<String, Object?> toJson() => {
    'id': id,
    'kind': kind,
    'status': status,
    'title': title,
    'orderCode': orderCode,
    'bags': bags,
    'orderId': orderId,
    'zoneAr': zone?.ar,
    'zoneFr': zone?.fr,
    'from': from?.toIso8601String(),
    'to': to?.toIso8601String(),
    'phone': phone,
    'line': line,
    'note': note,
    'lat': lat,
    'lng': lng,
    'letters': letters,
    'pieces': pieces,
    'laundryDueAt': laundryDueAt?.toIso8601String(),
    'amountDue': amountDue,
    'arrivedAt': arrivedAt?.toIso8601String(),
    'calls': calls,
  };

  factory DayStop.fromJson(Map<String, dynamic> json) => DayStop(
    id: json['id'] as String,
    kind: json['kind'] as String,
    status: json['status'] as String,
    title: json['title'] as String,
    orderCode: json['orderCode'] as String,
    bags: json['bags'] as int,
    orderId: json['orderId'] as String?,
    zone: json['zoneAr'] == null
        ? null
        : Name(ar: json['zoneAr'] as String, fr: json['zoneFr'] as String),
    from: _date(json['from']),
    to: _date(json['to']),
    phone: json['phone'] as String?,
    line: json['line'] as String?,
    note: json['note'] as String?,
    lat: (json['lat'] as num?)?.toDouble(),
    lng: (json['lng'] as num?)?.toDouble(),
    letters: (json['letters'] as List).cast<String>(),
    pieces: json['pieces'] as int?,
    laundryDueAt: _date(json['laundryDueAt']),
    amountDue: json['amountDue'] as int?,
    arrivedAt: _date(json['arrivedAt']),
    calls: json['calls'] as int? ?? 0,
  );
}

DateTime? _date(Object? text) =>
    text == null ? null : DateTime.parse(text as String);

/// One mission: the bags are taken on one side and brought to the other. From the customer to the laundry, or from the
/// laundry to the customer. A leg is missing when only the other is left to do, as after a delivery that failed.
class Mission {
  const Mission({this.take, this.bring});

  final DayStop? take;
  final DayStop? bring;

  List<DayStop> get legs => [?take, ?bring];
  bool get isOpen => legs.any((leg) => leg.isOpen);
  bool get isDone => !isOpen && legs.every((leg) => leg.isDone);

  /// The clothes are washed and go back to the customer.
  bool get isWayBack =>
      legs.first.kind == StopKind.collect ||
      legs.first.kind == StopKind.delivery;

  bool has(DayStop? stop) => legs.any((leg) => leg.id == stop?.id);
}

/// The stops two by two, each mission where its first stop is in the round.
List<Mission> missionsOf(List<DayStop> stops) {
  final seen = <String>{};
  final missions = <Mission>[];
  for (final stop in stops) {
    if (!seen.add(stop.id)) continue;
    // One that failed stays alone: what was planned again is another mission.
    final other = stops
        .where(
          (s) =>
              stop.status != 'failed' &&
              s.status != 'failed' &&
              s.orderCode == stop.orderCode &&
              s.kind == _otherSide[stop.kind] &&
              !seen.contains(s.id),
        )
        .firstOrNull;
    if (other != null) seen.add(other.id);
    final takes = stop.kind == StopKind.pickup || stop.kind == StopKind.collect;
    missions.add(
      takes
          ? Mission(take: stop, bring: other)
          : Mission(take: other, bring: stop),
    );
  }
  return missions;
}

/// A day after today that already has work. A mission that the driver does earlier moves to today.
class ComingDay {
  const ComingDay({required this.day, required this.stops});

  final DateTime day;
  final List<DayStop> stops;

  List<Mission> get missions => missionsOf(stops);

  Map<String, Object?> toJson() => {
    'day': day.toIso8601String(),
    'stops': [for (final stop in stops) stop.toJson()],
  };

  factory ComingDay.fromJson(Map<String, dynamic> json) => ComingDay(
    day: DateTime.parse(json['day'] as String),
    stops: [
      for (final stop in json['stops'] as List)
        DayStop.fromJson((stop as Map).cast<String, dynamic>()),
    ],
  );
}

/// The driver's day: who he is, the stops in order, and the cash he holds.
class Day {
  const Day({
    required this.name,
    required this.phone,
    required this.onDuty,
    required this.cash,
    required this.stops,
    this.coming = const [],
    this.dispatchPhone,
    this.vehicle,
    this.cashLimit,
  });

  final String name;
  final String phone;
  final bool onDuty;
  final int cash;
  final List<DayStop> stops;
  final List<ComingDay> coming;

  /// Whom to call when an order is stuck.
  final String? dispatchPhone;
  final String? vehicle;
  final int? cashLimit;

  int get remaining => missions.where((mission) => mission.isOpen).length;
  int get done => missions.where((mission) => mission.isDone).length;

  List<Mission> get missions => missionsOf(stops);

  /// What he has to do, today and later, whatever day it moves to.
  Set<String> get work => {
    for (final stop in [...stops, for (final day in coming) ...day.stops])
      if (stop.kind == StopKind.pickup || stop.kind == StopKind.delivery)
        '${stop.orderCode} ${stop.kind}',
  };

  /// The mission of a coming day that has this stop.
  ({DateTime day, Mission mission})? findComing(String id) {
    for (final later in coming) {
      for (final mission in later.missions) {
        if (mission.legs.any((leg) => leg.id == id)) {
          return (day: later.day, mission: mission);
        }
      }
    }
    return null;
  }

  DayStop? find(String id) => stops.where((stop) => stop.id == id).firstOrNull;

  /// Bags that are not collected cannot be left, nor delivered.
  bool isBlocked(DayStop stop) {
    final first = switch (stop.kind) {
      StopKind.dropoff => StopKind.pickup,
      StopKind.delivery => StopKind.collect,
      _ => null,
    };
    return first != null &&
        stops.any(
          (s) => s.orderCode == stop.orderCode && s.kind == first && s.isOpen,
        );
  }

  /// Where the bags go after this stop: from the customer to the laundry, and from the laundry to the customer.
  DayStop? following(DayStop stop) {
    final then = switch (stop.kind) {
      StopKind.pickup => StopKind.dropoff,
      StopKind.collect => StopKind.delivery,
      _ => null,
    };
    return stops
        .where(
          (s) => s.orderCode == stop.orderCode && s.kind == then && s.isOpen,
        )
        .firstOrNull;
  }

  /// The stop the driver is on, else the first one he can do.
  DayStop? get next =>
      stops
          .where((s) => s.status == 'en_route' || s.status == 'arrived')
          .firstOrNull ??
      stops.where((s) => s.isOpen && !isBlocked(s)).firstOrNull;

  /// The open stops of this kind at the same laundry: they are done together.
  List<DayStop> together(DayStop stop) => [
    for (final s in stops)
      if (s.kind == stop.kind &&
          s.line == stop.line &&
          s.isOpen &&
          s.hasDetails &&
          !isBlocked(s))
        s,
  ];

  Day copyWith({
    bool? onDuty,
    int? cash,
    List<DayStop>? stops,
    String? dispatchPhone,
  }) => Day(
    name: name,
    phone: phone,
    onDuty: onDuty ?? this.onDuty,
    cash: cash ?? this.cash,
    stops: stops ?? this.stops,
    coming: coming,
    dispatchPhone: dispatchPhone ?? this.dispatchPhone,
    vehicle: vehicle,
    cashLimit: cashLimit,
  );

  Day replace(String id, DayStop Function(DayStop) change) => copyWith(
    stops: [for (final stop in stops) stop.id == id ? change(stop) : stop],
  );

  /// The day as it is once the server has this action too. The server's own answer comes later and wins.
  Day after(QueuedAction action) {
    final stop = find(action.target);
    if (stop == null || !stop.isOpen) return this;
    Day reach(String status) => replace(stop.id, (s) => s.reach(status));
    Day sibling(String kind, DayStop? Function(DayStop) change) => copyWith(
      stops: [
        for (final s in stops)
          if (s.orderCode == stop.orderCode && s.kind == kind && s.isOpen)
            ?change(s)
          else
            s,
      ],
    );
    switch (action.kind) {
      case 'start':
        return reach('en_route');
      case 'arrive':
        return replace(
          stop.id,
          (s) => s.reach('arrived').copyWith(arrivedAt: action.at),
        );
      case 'pickup':
        final letters = (action.body['bagLetters'] as List).cast<String>();
        return sibling(
          StopKind.dropoff,
          (s) => s.copyWith(letters: letters, bags: letters.length),
        ).replace(stop.id, (s) => s.reach('done'));
      case 'dropoff':
        return reach('handed_over');
      case 'collect':
        return reach('done');
      case 'deliver':
        final paid = action.body['method'] == 'cash'
            ? action.body['amount'] as int
            : 0;
        return reach('done').copyWith(cash: cash + paid);
      case 'fail':
        // What depended on it leaves the round with it.
        final then = switch (stop.kind) {
          StopKind.pickup => StopKind.dropoff,
          StopKind.collect => StopKind.delivery,
          _ => '',
        };
        return sibling(
          then,
          (_) => null,
        ).replace(stop.id, (s) => s.copyWith(status: 'failed'));
      default:
        return this;
    }
  }

  Map<String, Object?> toJson() => {
    'name': name,
    'phone': phone,
    'onDuty': onDuty,
    'cash': cash,
    'dispatchPhone': dispatchPhone,
    'vehicle': vehicle,
    'cashLimit': cashLimit,
    'stops': [for (final stop in stops) stop.toJson()],
    'coming': [for (final day in coming) day.toJson()],
  };

  factory Day.fromJson(Map<String, dynamic> json) => Day(
    name: json['name'] as String,
    phone: json['phone'] as String,
    onDuty: json['onDuty'] as bool,
    cash: json['cash'] as int,
    dispatchPhone: json['dispatchPhone'] as String?,
    vehicle: json['vehicle'] as String?,
    cashLimit: json['cashLimit'] as int?,
    coming: [
      for (final day in json['coming'] as List? ?? [])
        ComingDay.fromJson((day as Map).cast<String, dynamic>()),
    ],
    stops: [
      for (final stop in json['stops'] as List)
        DayStop.fromJson((stop as Map).cast<String, dynamic>()),
    ],
  );
}

/// The server's day with everything this phone did since. An order that was refused stays as the server has it.
Day dayWith(Day server, List<QueuedAction> actions) {
  final paused = <String>{};
  var day = server;
  for (final action in actions) {
    if (action.refused != null) paused.add(action.group);
    if (!paused.contains(action.group)) day = day.after(action);
  }
  return day;
}
