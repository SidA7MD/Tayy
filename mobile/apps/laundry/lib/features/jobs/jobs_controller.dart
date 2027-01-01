import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thiyabi_api/session/session.dart';
import 'package:thiyabi_api/thiyabi_api.dart';
import 'package:thiyabi_core/thiyabi_core.dart';

import '../../providers.dart';
import 'jobs_repository.dart';

class JobsState {
  const JobsState({this.jobs, this.me, this.supportPhone, this.problem});

  /// Null until the first answer, from the phone or from the server.
  final List<LaundryJob>? jobs;
  final LaundryMe? me;
  final String? supportPhone;

  /// The API's code of the last refresh that failed. The jobs are then the last known ones.
  final String? problem;

  LaundryJob? find(String id) =>
      jobs?.where((job) => job.orderId == id).firstOrNull;

  JobsState copyWith({
    List<LaundryJob>? jobs,
    LaundryMe? me,
    String? supportPhone,
    String? problem,
  }) => JobsState(
    jobs: jobs ?? this.jobs,
    me: me ?? this.me,
    supportPhone: supportPhone ?? this.supportPhone,
    problem: problem,
  );
}

/// The jobs of the laundry. Without network they stay readable; an action needs the network, and can be tried again.
class JobsController extends Notifier<JobsState> {
  /// Changes with every action, so that a list asked for before it cannot bring the old state back.
  int _turn = 0;

  /// The key of an action whose answer was lost: the next try sends the same one.
  final _keys = <String, String>{};

  JobsRepository get _repository => ref.read(jobsRepositoryProvider);
  Preferences get _preferences => ref.read(preferencesProvider);

  @override
  JobsState build() => const JobsState();

  Future<void> refresh() async {
    if (state.jobs == null) await _readPhone();
    final turn = _turn;
    try {
      final (jobs, me) = await (_repository.jobs(), _repository.me()).wait;
      if (!ref.mounted || turn != _turn) return;
      state = state.copyWith(jobs: jobs, me: me);
      _keep();
    } catch (error) {
      if (!ref.mounted || turn != _turn) return;
      state = state.copyWith(problem: _codeOf(error));
      return;
    }
    if (state.supportPhone != null) return;
    try {
      final phone = await _repository.supportPhone();
      if (ref.mounted && turn == _turn) {
        state = state.copyWith(supportPhone: phone);
      }
    } on ApiProblem {
      // asked again with the next refresh
    }
  }

  Future<void> _readPhone() async {
    final saved = await _preferences.laundryJobs();
    if (saved == null || !ref.mounted || state.jobs != null) return;
    try {
      state = state.copyWith(
        jobs: [
          for (final job in jsonDecode(saved) as List)
            LaundryJob.fromJson(job as Map<String, dynamic>),
        ],
      );
    } catch (_) {
      // written by an older version of the app: the server has them
    }
  }

  void _keep() => _preferences
      .setLaundryJobs(
        jsonEncode([for (final job in state.jobs ?? []) job.toJson()]),
      )
      .ignore();

  Future<String?> receive(String id, List<String> letters) => _act(
    'receive/$id/${letters.join()}',
    (key) => _repository.receive(id, key, letters),
  );

  Future<String?> count(String id, Map<String, int> pieces) async {
    final code = await _act(
      'count/$id/${jsonEncode(pieces)}',
      (key) => _repository.count(id, key, pieces),
    );
    if (code == null) await keepCount(id, null);
    return code;
  }

  Future<String?> ready(String id) =>
      _act('ready/$id', (key) => _repository.ready(id, key));

  /// Null when the server did it, or the code of its refusal.
  Future<String?> _act(
    String action,
    Future<LaundryJob> Function(String key) send,
  ) async {
    _turn++;
    try {
      final job = await send(_keys[action] ??= newIdempotencyKey());
      _keys.remove(action);
      if (!ref.mounted) return null;
      _turn++;
      state = state.copyWith(
        jobs: [
          for (final old in state.jobs ?? <LaundryJob>[])
            old.orderId == job.orderId ? job : old,
        ],
      );
      _keep();
      return null;
    } on ApiProblem catch (problem) {
      // Without an answer it may have happened: the same key again. A refusal is an answer.
      if (!problem.offline) _keys.remove(action);
      if (ref.mounted && problem.code == 'invalid_transition') {
        refresh().ignore(); // someone else was faster: show the job as it is
      }
      return problem.code;
    }
  }

  Future<String?> report(String id, IssueInput issue, String? photo) async {
    final action = 'issue/$id/${issue.type}/${issue.description}';
    try {
      final file = photo == null ? null : await _repository.sendPhoto(photo);
      await _repository.report(
        id,
        _keys[action] ??= newIdempotencyKey(),
        IssueInput(
          type: issue.type,
          description: issue.description,
          fileIds: file == null ? null : [file],
        ),
      );
      _keys.remove(action);
      if (ref.mounted) refresh().ignore();
      return null;
    } catch (error) {
      final code = _codeOf(error);
      // A new photo has a new id, and the same key with another content would be refused.
      if (code != 'offline' || photo != null) _keys.remove(action);
      return code;
    }
  }

  Future<String?> setAvailability(bool accepting) async {
    _turn++;
    try {
      final me = await _repository.setAvailability(accepting);
      if (ref.mounted) state = state.copyWith(me: me);
      return null;
    } on ApiProblem catch (problem) {
      return problem.code;
    }
  }

  /// The count someone started on this phone, by category.
  Future<Map<String, int>?> startedCount(String id) async =>
      (await _counts())[id];

  /// Null forgets it.
  Future<void> keepCount(String id, Map<String, int>? pieces) async {
    final counts = await _counts();
    // Orders that left take their counts with them.
    counts.removeWhere((order, _) => state.find(order) == null);
    if (pieces == null) {
      counts.remove(id);
    } else {
      counts[id] = pieces;
    }
    await _preferences.setLaundryCounts(
      counts.isEmpty ? null : jsonEncode(counts),
    );
  }

  Future<Map<String, Map<String, int>>> _counts() async {
    try {
      final saved = await _preferences.laundryCounts();
      return {
        if (saved != null)
          for (final MapEntry(:key, :value)
              in (jsonDecode(saved) as Map<String, dynamic>).entries)
            key: (value as Map<String, dynamic>).cast<String, int>(),
      };
    } on FormatException {
      return {};
    }
  }

  /// Nothing of one laundry stays on the phone for the next.
  Future<void> reset() async {
    _turn++;
    _keys.clear();
    state = const JobsState();
    await _preferences.setLaundryJobs(null);
    await _preferences.setLaundryCounts(null);
  }

  /// Two requests that run together fail together: the first problem is the one to show.
  static String _codeOf(Object error) => switch (error) {
    ApiProblem(:final code) => code,
    ParallelWaitError(:final (AsyncError?, AsyncError?) errors) =>
      ApiProblem.from((errors.$1 ?? errors.$2)!.error).code,
    _ => ApiProblem.from(error).code,
  };
}

final jobsProvider = NotifierProvider<JobsController, JobsState>(
  JobsController.new,
);
