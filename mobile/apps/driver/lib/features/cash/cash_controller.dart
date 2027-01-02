import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thiyabi_api/session/session.dart';
import 'package:thiyabi_api/thiyabi_api.dart';
import 'package:thiyabi_core/thiyabi_core.dart';

import '../day/day_controller.dart';
import 'cash_repository.dart';

/// The cash he holds, and giving it to the office.
class CashController extends AsyncNotifier<CashStatement> {
  /// The key of a handover whose answer was lost: the next try sends the same one.
  final _keys = <int, String>{};

  @override
  Future<CashStatement> build() => ref.watch(cashRepositoryProvider).cash();

  /// Null when the office has been told, or the code of the refusal.
  Future<String?> handOver(int declared) async {
    final repository = ref.read(cashRepositoryProvider);
    try {
      await repository.handOver(
        declared,
        _keys[declared] ??= newIdempotencyKey(),
      );
      _keys.clear();
      if (!ref.mounted) return null;
      state = await AsyncValue.guard(repository.cash);
      if (!ref.mounted) return null;
      ref.invalidate(handoversProvider);
      ref
          .read(dayProvider.notifier)
          .refresh()
          .ignore(); // its cash starts again
      return null;
    } on ApiProblem catch (problem) {
      if (!problem.offline) _keys.remove(declared);
      return problem.code;
    }
  }
}

final cashProvider =
    AsyncNotifierProvider.autoDispose<CashController, CashStatement>(
      CashController.new,
      retry: (_, _) => null, // the screen has its own "try again"
    );

final handoversProvider = FutureProvider.autoDispose<List<Handover>>(
  (ref) => ref.watch(cashRepositoryProvider).handovers(),
  retry: (_, _) => null,
);

/// A month of work, asked for as 2026-12.
final pastProvider = FutureProvider.autoDispose.family<DriverHistory, String>(
  (ref, month) => ref.watch(cashRepositoryProvider).history(month),
  retry: (_, _) => null,
);
