import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:thiyabi_core/thiyabi_core.dart';

/// The driver's queue, with a clock and a timer the test moves.
void main() {
  late DateTime now;
  late String? saved;
  late List<String> sent;
  late SendResult Function(QueuedAction action) answer;
  late List<(Duration, void Function())> timers;

  setUp(() {
    now = DateTime.utc(2027, 1, 4, 16);
    saved = null;
    sent = [];
    answer = (_) => const Sent();
    timers = [];
  });

  OfflineQueue queue({
    Future<QueuedAction?> Function(QueuedAction)? prepare,
    QueuedAction? Function(QueuedAction, String)? onRefused,
  }) => OfflineQueue(
    read: () async => saved,
    write: (json) async => saved = json,
    send: (action) async {
      sent.add('${action.group}:${action.kind}');
      return answer(action);
    },
    prepare: prepare,
    onRefused: onRefused,
    clock: () => now,
    timer: (wait, then) {
      timers.add((wait, then));
      return Timer(Duration.zero, () {})..cancel();
    },
  );
  QueuedAction action(String group, String kind, {String? photo}) =>
      QueuedAction(
        group: group,
        kind: kind,
        target: 's-$group',
        body: {'occurredAt': now.toIso8601String()},
        at: now,
        photo: photo,
      );

  test('closing the app loses nothing, and the order is kept', () async {
    answer = (_) => const TryLater();
    final first = queue();
    await first.add(action('a', 'start'));
    await first.add(action('a', 'arrive'));
    await first.flush();
    final keys = [for (final a in first.actions) a.key];

    answer = (_) => const Sent();
    sent.clear();
    final second = queue();
    await second.load();
    expect([for (final a in second.actions) a.key], keys);
    await second.flush();

    expect(sent, ['a:start', 'a:arrive']);
    expect(second.isEmpty, isTrue);
    expect(jsonDecode(saved!), isEmpty);
  });

  test(
    'without an answer it waits 2 s, 10 s, 1 min and 5 min, same key',
    () async {
      final keys = <String>{};
      answer = (action) {
        keys.add(action.key);
        return const TryLater();
      };
      final q = queue();
      await q.add(action('a', 'start'));
      for (var i = 0; i < 5; i++) {
        await q.flush();
      }

      expect(
        [for (final (wait, _) in timers) wait.inSeconds],
        [2, 10, 60, 300, 300],
      );
      expect(keys, hasLength(1));

      answer = (_) => const Sent();
      timers.last.$2();
      await q.flush();
      expect(q.isEmpty, isTrue);
    },
  );

  test('a refusal stops its order only', () async {
    answer = (a) => a.group == 'a' && a.kind == 'pickup'
        ? const Refused('invalid_transition')
        : const Sent();
    final q = queue();
    await q.add(action('a', 'pickup'));
    await q.add(action('a', 'dropoff'));
    await q.add(action('b', 'start'));
    await q.flush();

    expect(sent, ['a:pickup', 'b:start']);
    expect(q.actions.first.refused, 'invalid_transition');
    await q.discard('a');
    expect(q.isEmpty, isTrue);
  });

  test(
    'a wrong code that comes back late goes again as a new request',
    () async {
      final keys = <String>[];
      answer = (a) {
        keys.add(a.key);
        return keys.length == 1 ? const Refused('code_wrong') : const Sent();
      };
      final q = queue(
        onRefused: (a, code) => code == 'code_wrong'
            ? a.again(now.add(const Duration(minutes: 2)))
            : null,
      );
      await q.add(action('a', 'pickup'));
      await q.flush();
      expect(keys, hasLength(1));
      expect(timers.single.$1, const Duration(minutes: 2, seconds: 1));

      now = now.add(const Duration(minutes: 3));
      await q.flush();
      expect(keys.toSet(), hasLength(2));
      expect(q.isEmpty, isTrue);
    },
  );

  test('a photo is sent once, and every try has the same content', () async {
    var uploads = 0;
    final bodies = <String>[];
    answer = (a) {
      bodies.add(jsonEncode(a.body));
      return bodies.length == 1 ? const TryLater() : const Sent();
    };
    final q = queue(
      prepare: (a) async {
        uploads++;
        return uploads == 1
            ? null
            : a.withPhotoSent({
                ...a.body,
                'fileIds': ['f1'],
              });
      },
    );
    await q.add(action('a', 'fail', photo: '/tmp/a.jpg'));
    await q.flush(); // the photo did not leave
    expect(bodies, isEmpty);
    await q.flush();
    await q.flush();

    expect(uploads, 2);
    expect(bodies.toSet(), hasLength(1));
    expect(bodies.first, contains('f1'));
  });

  test('something added during a try is sent too', () async {
    final q = queue();
    answer = (a) {
      if (a.kind == 'start') q.add(action('b', 'start2')).ignore();
      return const Sent();
    };
    await q.add(action('a', 'start'));
    await q.flush();
    expect(sent, ['a:start', 'b:start2']);
  });
}
