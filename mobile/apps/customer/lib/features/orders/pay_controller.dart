import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thiyabi_api/session/session.dart';
import 'package:thiyabi_api/thiyabi_api.dart';
import 'package:thiyabi_core/thiyabi_core.dart';

import '../home/home_controller.dart';
import 'order_controller.dart';
import 'orders_controller.dart';
import 'orders_repository.dart';

/// Where a payment with Bankily is.
enum PayPhase {
  /// The number and the passcode are asked.
  form,

  /// Bankily was asked and has not answered: about 20 seconds.
  waiting,

  /// No clear answer yet. The money may have left: nobody is asked to pay again.
  unclear,
  paid,
}

class PayState {
  const PayState(this.phase, [this.problem]);

  final PayPhase phase;

  /// Why the last try did not work: a code of the API, or `payment_refused`.
  final String? problem;
}

/// One payment, followed until Bankily has said yes or no. It stops when the screen closes; the server goes on without it.
class PayController extends Notifier<PayState> {
  PayController(this.orderId);

  final String orderId;
  Timer? _timer;

  @override
  PayState build() {
    ref.onDispose(() => _timer?.cancel());
    return const PayState(PayPhase.form);
  }

  Future<void> pay(String phone, String passcode) async {
    if (state.phase != PayPhase.form) return;
    state = const PayState(PayPhase.waiting);
    // A lost answer is asked for again with the same key, so the money is asked for once.
    final key = newIdempotencyKey();
    while (true) {
      try {
        final payment = await ref
            .read(ordersRepositoryProvider)
            .pay(orderId, phone: phone, passcode: passcode, key: key);
        if (!ref.mounted) return;
        return await _follow(payment);
      } catch (error) {
        if (!ref.mounted) return;
        final problem = ApiProblem.from(error);
        if (!problem.offline && problem.code != 'work_in_progress') {
          state = PayState(PayPhase.form, problem.code);
          _readAgain();
          return;
        }
        state = const PayState(PayPhase.unclear);
        await _pause();
      }
    }
  }

  Future<void> _follow(Payment first) async {
    var payment = first;
    while (payment.status == PaymentStatusEnum.pending) {
      state = const PayState(PayPhase.unclear);
      await _pause();
      try {
        payment = await ref.read(ordersRepositoryProvider).payment(payment.id);
      } catch (_) {
        // without network the question is asked again
      }
      if (!ref.mounted) return;
    }
    state = payment.status == PaymentStatusEnum.confirmed
        ? const PayState(PayPhase.paid)
        : const PayState(PayPhase.form, 'payment_refused');
    _readAgain();
  }

  void _readAgain() => ref
    ..invalidate(orderProvider(orderId))
    ..invalidate(homeProvider)
    ..invalidate(ordersProvider);

  /// Three seconds, or never when the screen closes first.
  Future<void> _pause() {
    final done = Completer<void>();
    _timer = Timer(const Duration(seconds: 3), done.complete);
    return done.future;
  }
}

final payProvider = NotifierProvider.autoDispose
    .family<PayController, PayState, String>(PayController.new);
