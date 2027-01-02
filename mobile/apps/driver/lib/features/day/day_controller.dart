import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thiyabi_api/session/session.dart';
import 'package:thiyabi_api/thiyabi_api.dart';
import 'package:thiyabi_core/thiyabi_core.dart';

import '../../providers.dart';
import '../sign_in/sign_in_controller.dart';
import 'day.dart';
import 'day_repository.dart';

/// Everything the screens of the round need.
class DayState {
  const DayState({
    this.server,
    this.actions = const [],
    this.watched = const {},
    this.problem,
  });

  /// What the server last said. Null until the first load.
  final Day? server;
  final List<QueuedAction> actions;

  /// Actions whose screen waits for the answer. They count once it is there, or once the driver may leave without it.
  final Set<String> watched;

  /// Why the last load failed: `offline`, or the API's code.
  final String? problem;

  Day? get day => server == null
      ? null
      : dayWith(server!, [
          for (final action in actions)
            if (!watched.contains(action.key)) action,
        ]);

  /// Orders the server refused: someone has to call dispatch.
  List<QueuedAction> get refused => [
    for (final action in actions)
      if (action.refused != null) action,
  ];

  int get unsent => actions.length;

  DayState _with({
    Day? server,
    List<QueuedAction>? actions,
    Set<String>? watched,
    String? problem,
  }) => DayState(
    server: server ?? this.server,
    actions: actions ?? this.actions,
    watched: watched ?? this.watched,
    problem: problem ?? (server == null ? this.problem : null),
  );
}

/// Every action is on the phone first, and sent after. The round on screen is the server's with those actions on top.
class DayController extends Notifier<DayState> {
  /// Long enough for a slow answer, short enough for someone who waits at a door.
  static const _patience = Duration(seconds: 5);

  /// The API refuses a wrong code that is fresher than two minutes, and flags an older one.
  static const _lateCode = Duration(minutes: 2, seconds: 5);

  late final OfflineQueue _queue;
  late final Future<void> _ready;

  Future<void>? _loading;

  /// Early starts whose answer did not come.
  final _early = <String, (String, DateTime)>{};

  DayRepository get _repository => ref.read(dayRepositoryProvider);
  Preferences get _preferences => ref.read(preferencesProvider);

  @override
  DayState build() {
    final preferences = ref.read(preferencesProvider);
    _queue = OfflineQueue(
      read: preferences.driverQueue,
      write: preferences.setDriverQueue,
      send: _send,
      prepare: (action) => _repository.sendPhoto(action),
      onRefused: (action, code) =>
          // Nobody is there to type it again: the bags have left.
          code == 'code_wrong' && !state.watched.contains(action.key)
          ? action.again(action.at.add(_lateCode))
          : null,
      onChanged: () {
        if (ref.mounted) state = state._with(actions: _queue.actions);
      },
      clock: ref.read(clockProvider),
    );
    ref.onDispose(_queue.close);
    // The names of the laundries come from the API, in the language of the app.
    ref.listen(localeProvider, (_, _) {
      if (state.server != null) _load().ignore();
    });
    _ready = _open();
    return const DayState();
  }

  /// What the phone kept, at once; then the server.
  Future<void> _open() async {
    await null; // the first state is set before this changes it
    final saved = await _preferences.driverDay();
    await _queue.load();
    if (!ref.mounted || saved == null || saved.isEmpty) return;
    state = state._with(
      server: Day.fromJson(jsonDecode(saved) as Map<String, dynamic>),
    );
  }

  Future<void> refresh() async {
    await _ready;
    await _queue.flush();
    await _load();
  }

  Future<void> _load() =>
      _loading ??= _doLoad().whenComplete(() => _loading = null);

  Future<void> _doLoad() async {
    if (!ref.mounted) return;
    try {
      final day = await _repository.load(state.server);
      if (!ref.mounted) return;
      state = state._with(server: day);
      await _save();
    } catch (error) {
      if (!ref.mounted) return;
      final code = ApiProblem.from(error).code;
      state = state._with(problem: code);
      // Signed in with a PIN that was handed over: nothing else works until it is changed.
      if (code == 'forbidden') {
        ref.read(accessProvider.notifier).set(Access.newPin);
      }
    }
  }

  Future<SendResult> _send(QueuedAction action) async {
    final result = await _repository.send(action);
    // The server's day moves before the action leaves the queue, so the screen never steps back.
    if (result is Sent && ref.mounted && state.server != null) {
      state = state._with(server: state.server!.after(action));
      await _save();
    }
    return result;
  }

  /// Keeps what the driver did and sends it. Answers the API's code when it refuses while he waits, else null: sent, or
  /// waiting for the network.
  Future<String?> act(
    DayStop stop,
    String kind, [
    Map<String, Object?> body = const {},
    String? photo,
  ]) async {
    await _ready;
    final at = ref.read(clockProvider)().toUtc();
    final action = QueuedAction(
      group: stop.orderId!,
      kind: kind,
      target: stop.id,
      body: {...body, 'occurredAt': at.toIso8601String()},
      at: at,
      photo: photo,
    );
    state = state._with(watched: {...state.watched, action.key});
    await _queue.add(action);
    await _queue.flush().timeout(_patience, onTimeout: () {});
    state = state._with(watched: {...state.watched}..remove(action.key));
    final refused = _queue.find(action.key)?.refused;
    if (refused == null) return null;
    await _queue.remove(action.key);
    // Nothing to type again: the world changed, so look at it.
    if (refused != 'code_wrong') unawaited(_load());
    return refused;
  }

  /// The driver was told that an order is stuck, and has called.
  Future<void> forget(String group) async {
    await _queue.discard(group);
    await refresh();
  }

  /// Needs the network. Answers the code of a refusal, else null.
  Future<String?> setDuty(bool onDuty) async {
    try {
      final now = await _repository.setDuty(onDuty);
      state = state._with(server: state.server?.copyWith(onDuty: now));
      await _save();
      return null;
    } catch (error) {
      return ApiProblem.from(error).code;
    }
  }

  /// Sets off for a mission of a coming day, which then belongs to today. Answers the code of a refusal, else null.
  Future<String?> startEarly(DayStop stop) async {
    final (key, at) = _early.putIfAbsent(
      stop.id,
      () => (newIdempotencyKey(), ref.read(clockProvider)().toUtc()),
    );
    try {
      await _repository.startEarly(stop.id, key, at);
    } catch (error) {
      final problem = ApiProblem.from(error);
      // Without an answer it may have arrived: the next try sends the same one.
      if (!problem.offline) _early.remove(stop.id);
      return problem.code;
    }
    _early.remove(stop.id);
    // A load that began before does not know it yet.
    await _loading;
    await _load();
    return null;
  }

  Future<void> called(DayStop stop) async {
    final server = state.server;
    if (server == null) return;
    state = state._with(
      server: server.replace(stop.id, (s) => s.copyWith(calls: s.calls + 1)),
    );
    await _save();
  }

  /// Another driver on this phone starts from nothing.
  Future<void> reset() async {
    await _ready;
    await _queue.clear();
    await _preferences.setDriverDay(null);
    state = const DayState();
  }

  Future<void> _save() => _preferences.setDriverDay(
    state.server == null ? null : jsonEncode(state.server!.toJson()),
  );
}

/// What is needed at the door of a stop that is not in the round of today.
final stopDetailsProvider = FutureProvider.autoDispose.family<Stop, String>(
  (ref, id) => ref.watch(dayRepositoryProvider).details(id),
);

final dayProvider = NotifierProvider<DayController, DayState>(
  DayController.new,
);
