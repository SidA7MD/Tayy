import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:thiyabi_core/thiyabi_core.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../words.dart';
import '../sign_in/sign_in_views.dart';
import 'order_controller.dart';
import 'pay_controller.dart';

/// Paying with Bankily: the number and the passcode, then waiting, paid, refused, or still checking.
class PayView extends ConsumerStatefulWidget {
  const PayView({super.key, required this.orderId});

  final String orderId;

  @override
  ConsumerState<PayView> createState() => _PayViewState();
}

class _PayViewState extends ConsumerState<PayView> {
  final _phone = TextEditingController();
  final _passcode = TextEditingController();
  bool _tried = false;

  @override
  void dispose() {
    _phone.dispose();
    _passcode.dispose();
    super.dispose();
  }

  bool get _rightCode => RegExp(r'^\d{4,8}$').hasMatch(_passcode.text);

  void _leave() => context.canPop()
      ? context.pop()
      : context.go('/orders/${widget.orderId}');

  void _pay() {
    final phone = mauritanianPhone(_phone.text);
    setState(() => _tried = true);
    if (phone == null || !_rightCode) return;
    FocusScope.of(context).unfocus();
    final passcode = _passcode.text;
    _passcode.clear(); // it works once
    setState(() => _tried = false);
    ref.read(payProvider(widget.orderId).notifier).pay(phone, passcode);
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final state = ref.watch(payProvider(widget.orderId));
    final order = ref.watch(orderProvider(widget.orderId)).value;
    final total = order?.price?.total;
    final asking = state.phase == PayPhase.form;
    return ThiyabiScreen(
      header: ThiyabiHeader(
        title: t.payWithBankily,
        subtitle: order == null ? null : isolate(order.code),
        back: (label: t.goBack, onPressed: _leave),
      ),
      bottom: switch (state.phase) {
        PayPhase.form => ThiyabiButton(
          label: total == null
              ? t.payNow
              : t.payAmount(formatMoney(total, localeOf(t))),
          onPressed: _pay,
        ),
        PayPhase.waiting => null,
        _ => ThiyabiButton(label: t.seeOrder, onPressed: _leave),
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (total != null) ...[
            ThiyabiAmount(
              label: state.phase == PayPhase.paid ? t.payment_paid : t.toPay,
              amount: formatMoney(total, localeOf(t)),
            ),
            const SizedBox(height: 20),
          ],
          if (asking) ...[
            if (state.problem case final code?) ...[
              _Refused(text: refusal(t, code)),
              const SizedBox(height: 16),
            ],
            Text(t.payHow, style: ThiyabiText.body),
            const SizedBox(height: 16),
            ThiyabiField(
              label: t.bankilyPhone,
              controller: _phone,
              keyboardType: TextInputType.phone,
              prefix: '+222',
              ltr: true,
              maxLength: 11,
              error: _tried && mauritanianPhone(_phone.text) == null
                  ? t.phoneWrong
                  : null,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 14),
            ThiyabiField(
              label: t.bankilyCode,
              controller: _passcode,
              keyboardType: TextInputType.number,
              ltr: true,
              maxLength: 8,
              error: _tried && !_rightCode ? t.bankilyCodeWrong : null,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 10),
            Text(t.bankilyCodeSafe, style: ThiyabiText.second),
          ] else
            _Progress(phase: state.phase),
        ],
      ),
    );
  }
}

class _Refused extends StatelessWidget {
  const _Refused({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      padding: const EdgeInsetsDirectional.all(14),
      decoration: BoxDecoration(
        color: BadgeTone.red.background,
        borderRadius: ThiyabiRadius.control,
      ),
      child: Row(
        children: [
          Icon(ThiyabiIcons.warning, size: 20, color: BadgeTone.red.text),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: thiyabiText(
                14,
                FontWeight.w600,
                color: BadgeTone.red.text,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// One picture, one sentence, and what to do meanwhile.
class _Progress extends StatelessWidget {
  const _Progress({required this.phase});

  final PayPhase phase;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final (title, body) = switch (phase) {
      PayPhase.paid => (t.paidTitle, t.paidBody),
      PayPhase.unclear => (t.unclearTitle, t.unclearBody),
      _ => (t.waitingTitle, t.waitingBody),
    };
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(vertical: 28),
        child: Column(
          children: [
            SizedBox.square(
              dimension: 64,
              child: phase == PayPhase.paid
                  ? Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: BadgeTone.green.background,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        ThiyabiIcons.check,
                        size: 32,
                        color: BadgeTone.green.text,
                      ),
                    )
                  : const Padding(
                      padding: EdgeInsetsDirectional.all(10),
                      child: CircularProgressIndicator(),
                    ),
            ),
            const SizedBox(height: 18),
            Text(title, style: ThiyabiText.title, textAlign: TextAlign.center),
            const SizedBox(height: 6),
            Text(body, style: ThiyabiText.body, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
