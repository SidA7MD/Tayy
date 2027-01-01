import 'dart:async';
import 'dart:convert';

import 'idempotency.dart';

/// Something a person did on the phone, kept until the server has it (docs/05-mobile.md, "Working without network").
class QueuedAction {
  QueuedAction({
    required this.group,
    required this.kind,
    required this.target,
    required this.body,
    required this.at,
    String? key,
    this.photo,
    this.notBefore,
    this.refused,
  }) : key = key ?? newIdempotencyKey();

  /// The Idempotency-Key: the same one at every try, so nothing happens twice.
  final String key;

  /// Actions of one group, an order, are sent one after the other. Groups do not wait for each other.
  final String group;
  final String kind;
  final String target;
  final Map<String, Object?> body;

  /// When it happened, not when it is sent.
  final DateTime at;

  /// A photo on this phone, uploaded before the action.
  final String? photo;
  final DateTime? notBefore;

  /// The API's code, when it said no. The group then waits for the person.
  final String? refused;

  QueuedAction _with({
    String? key,
    Map<String, Object?>? body,
    DateTime? notBefore,
    String? refused,
    bool photoSent = false,
  }) => QueuedAction(
    key: key ?? this.key,
    group: group,
    kind: kind,
    target: target,
    body: body ?? this.body,
    at: at,
    photo: photoSent ? null : photo,
    notBefore: notBefore,
    refused: refused,
  );

  /// The same action as a new request, sent from [notBefore] on.
  QueuedAction again(DateTime notBefore) =>
      _with(key: newIdempotencyKey(), notBefore: notBefore);

  /// The photo is on the server: from now on, every try sends this body.
  QueuedAction withPhotoSent(Map<String, Object?> body) =>
      _with(body: body, photoSent: true);

  Map<String, Object?> toJson() => {
    'key': key,
    'group': group,
    'kind': kind,
    'target': target,
    'body': body,
    'at': at.toUtc().toIso8601String(),
    'photo': photo,
    'notBefore': notBefore?.toUtc().toIso8601String(),
    'refused': refused,
  };

  factory QueuedAction.fromJson(Map<String, dynamic> json) => QueuedAction(
    key: json['key'] as String,
    group: json['group'] as String,
    kind: json['kind'] as String,
    target: json['target'] as String,
    body: (json['body'] as Map).cast<String, Object?>(),
    at: DateTime.parse(json['at'] as String),
    photo: json['photo'] as String?,
    notBefore: json['notBefore'] == null
        ? null
        : DateTime.parse(json['notBefore'] as String),
    refused: json['refused'] as String?,
  );
}

/// What became of one try.
sealed class SendResult {
  const SendResult();
}

/// The server has it, now or from a try whose answer was lost.
class Sent extends SendResult {
  const Sent();
}

/// No network, no answer, or a server that is down: the same action goes again later.
class TryLater extends SendResult {
  const TryLater();
}

/// The server understood and said no: the world changed.
class Refused extends SendResult {
  const Refused(this.code);
  final String code;
}

/// The actions of this phone that the server does not have yet, oldest first. Every change is on the phone before it
/// counts, so closing the app loses nothing.
class OfflineQueue {
  OfflineQueue({
    required this.read,
    required this.write,
    required this.send,
    this.prepare,
    this.onRefused,
    this.onChanged,
    DateTime Function()? clock,
    Timer Function(Duration, void Function())? timer,
  }) : _clock = clock ?? DateTime.now,
       _startTimer = timer ?? Timer.new;

  /// After a try without an answer: 2 s, 10 s, 1 min, then every 5 min.
  static const pauses = [
    Duration(seconds: 2),
    Duration(seconds: 10),
    Duration(minutes: 1),
    Duration(minutes: 5),
  ];

  final Future<String?> Function() read;
  final Future<void> Function(String json) write;

  /// Must not throw: an unknown failure is [TryLater].
  final Future<SendResult> Function(QueuedAction action) send;

  /// What has to happen before the first try, such as sending a photo. Its result is saved, so that every try sends the
  /// same content. Null means later.
  final Future<QueuedAction?> Function(QueuedAction action)? prepare;

  /// May answer a refusal with another action in the place of the first. Null leaves the group waiting.
  final QueuedAction? Function(QueuedAction action, String code)? onRefused;
  final void Function()? onChanged;

  final DateTime Function() _clock;
  final Timer Function(Duration, void Function()) _startTimer;

  List<QueuedAction> _actions = const [];
  Future<void> _saving = Future.value();
  Future<void>? _running;
  Timer? _timer;
  bool _wanted = false;
  bool _closed = false;
  int _failures = 0;

  List<QueuedAction> get actions => _actions;
  bool get isEmpty => _actions.isEmpty;

  QueuedAction? find(String key) =>
      _actions.where((action) => action.key == key).firstOrNull;

  Future<void> load() async {
    final saved = await read();
    if (saved == null || saved.isEmpty) return;
    final loaded = [
      for (final json in jsonDecode(saved) as List)
        QueuedAction.fromJson((json as Map).cast<String, dynamic>()),
    ];
    // Something may have been added while the phone was reading.
    _actions = [...loaded, ..._actions];
    onChanged?.call();
  }

  Future<void> add(QueuedAction action) => _set([..._actions, action]);

  Future<void> remove(String key) =>
      _set(_actions.where((action) => action.key != key).toList());

  /// Forgets a group: the person was told, and someone else settles it.
  Future<void> discard(String group) =>
      _set(_actions.where((action) => action.group != group).toList());

  Future<void> clear() => _set(const []);

  /// Sends what can be sent. Ends when nothing is left to send now, or at the first try without an answer.
  Future<void> flush() {
    _wanted = true;
    return _running ??= _loop();
  }

  void close() {
    _closed = true;
    _timer?.cancel();
  }

  Future<void> _loop() async {
    await null; // so that _running is set before the loop can end
    try {
      while (_wanted && !_closed) {
        _wanted = false;
        await _sendAll();
      }
    } finally {
      _running = null;
    }
  }

  Future<void> _sendAll() async {
    _timer?.cancel();
    while (!_closed) {
      var action = _next();
      if (action == null) {
        _waitForLater();
        return;
      }
      if (action.photo != null && prepare != null) {
        final ready = await prepare!(action);
        if (ready == null) return _pause();
        await _replace(action.key, ready);
        action = ready;
      }
      switch (await send(action)) {
        case Sent():
          _failures = 0;
          await remove(action.key);
        case TryLater():
          return _pause();
        case Refused(:final code):
          _failures = 0;
          await _replace(
            action.key,
            onRefused?.call(action, code) ?? action._with(refused: code),
          );
      }
    }
  }

  /// The oldest action whose order waits for nothing.
  QueuedAction? _next() {
    final waiting = <String>{};
    for (final action in _actions) {
      if (waiting.contains(action.group)) continue;
      if (action.refused == null &&
          !(action.notBefore?.isAfter(_clock()) ?? false)) {
        return action;
      }
      waiting.add(action.group);
    }
    return null;
  }

  void _pause() {
    if (_closed) return;
    final wait = pauses[_failures.clamp(0, pauses.length - 1)];
    _failures++;
    _timer = _startTimer(wait, flush);
  }

  void _waitForLater() {
    final times = [
      for (final action in _actions)
        if (action.refused == null) ?action.notBefore,
    ]..sort();
    if (times.isEmpty || _closed) return;
    final wait = times.first.difference(_clock());
    _timer = _startTimer(
      wait.isNegative ? pauses.first : wait + const Duration(seconds: 1),
      flush,
    );
  }

  Future<void> _replace(String key, QueuedAction next) =>
      _set([for (final action in _actions) action.key == key ? next : action]);

  /// One write after the other: the last state is the one that stays.
  Future<void> _set(List<QueuedAction> next) {
    _actions = next;
    onChanged?.call();
    return _saving = _saving
        .catchError((Object _) {})
        .then((_) => write(jsonEncode(_actions)));
  }
}
