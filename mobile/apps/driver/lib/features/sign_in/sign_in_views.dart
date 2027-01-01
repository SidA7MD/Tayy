import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../words.dart';
import 'sign_in_controller.dart';

/// Eight local digits starting with 2, 3 or 4 become +222…
String? mauritanianPhone(String typed) {
  final digits = typed.replaceAll(RegExp(r'\D'), '');
  return RegExp(r'^[234]\d{7}$').hasMatch(digits) ? '+222$digits' : null;
}

bool _isPin(String text) => RegExp(r'^\d{6}$').hasMatch(text);

/// The dark frame of the two screens before the round.
class _Night extends ConsumerWidget {
  const _Night({
    required this.title,
    required this.subtitle,
    required this.fields,
    required this.button,
    this.error,
    this.foot,
  });

  final String title;
  final String subtitle;
  final List<Widget> fields;
  final Widget button;
  final String? error;
  final String? foot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L10n.of(context);
    return ThiyabiNight(
      foot: foot == null
          ? null
          : Text(
              foot!,
              textAlign: TextAlign.center,
              style: thiyabiText(
                12,
                FontWeight.w400,
                color: ThiyabiColors.onNavy,
              ),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: ThiyabiLanguagePill(
              label: t.otherLanguage,
              onPressed: ref.read(localeProvider.notifier).toggle,
            ),
          ),
          const SizedBox(height: 28),
          const Align(
            alignment: AlignmentDirectional.centerStart,
            child: ThiyabiMark(size: 76),
          ),
          const SizedBox(height: 22),
          Text(
            title,
            style: thiyabiText(26, FontWeight.w700, color: Colors.white),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: thiyabiText(
              14,
              FontWeight.w400,
              color: ThiyabiColors.onNavy,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 28),
          for (final field in fields) ...[field, const SizedBox(height: 16)],
          if (error case final code?) ...[
            Semantics(
              liveRegion: true,
              child: Text(
                refusal(t, code),
                style: thiyabiText(
                  14,
                  FontWeight.w400,
                  color: ThiyabiColors.amber,
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],
          const SizedBox(height: 4),
          button,
        ],
      ),
    );
  }
}

/// Screen 1, تسجيل الدخول: the phone and the six digits.
class SignInView extends ConsumerStatefulWidget {
  const SignInView({super.key});

  @override
  ConsumerState<SignInView> createState() => _SignInViewState();
}

class _SignInViewState extends ConsumerState<SignInView> {
  final _phone = TextEditingController();
  final _pin = TextEditingController();
  bool _checked = false;

  @override
  void dispose() {
    _phone.dispose();
    _pin.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() => _checked = true);
    final phone = mauritanianPhone(_phone.text);
    if (phone == null || !_isPin(_pin.text)) return;
    ref.read(signInProvider.notifier).signIn(phone, _pin.text);
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final flow = ref.watch(signInProvider);
    return _Night(
      title: t.appTitle,
      subtitle: t.tagline,
      error: flow.error,
      foot: t.accountsFromThiyabi,
      fields: [
        ThiyabiField(
          label: t.phone,
          controller: _phone,
          keyboardType: TextInputType.phone,
          ltr: true,
          prefix: '+222',
          onNavy: true,
          error: _checked && mauritanianPhone(_phone.text) == null
              ? t.phoneWrong
              : null,
        ),
        ThiyabiField(
          label: t.pin,
          controller: _pin,
          keyboardType: TextInputType.number,
          ltr: true,
          obscure: true,
          maxLength: 6,
          onNavy: true,
          error: _checked && !_isPin(_pin.text) ? t.pinWrong : null,
        ),
      ],
      button: ThiyabiButton(
        label: t.signIn,
        onPressed: flow.busy ? null : _submit,
      ),
    );
  }
}

/// The first sign-in: the PIN that was handed over becomes the driver's own.
class NewPinView extends ConsumerStatefulWidget {
  const NewPinView({super.key});

  @override
  ConsumerState<NewPinView> createState() => _NewPinViewState();
}

class _NewPinViewState extends ConsumerState<NewPinView> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _again = TextEditingController();
  bool _checked = false;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _again.dispose();
    super.dispose();
  }

  void _submit(String? known) {
    setState(() => _checked = true);
    final current = known ?? _current.text;
    if (!_isPin(current) || !_isPin(_next.text) || _again.text != _next.text) {
      return;
    }
    ref.read(signInProvider.notifier).changePin(current, _next.text);
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final flow = ref.watch(signInProvider);
    ThiyabiField pin(String label, TextEditingController text, String? error) =>
        ThiyabiField(
          label: label,
          controller: text,
          keyboardType: TextInputType.number,
          ltr: true,
          obscure: true,
          maxLength: 6,
          onNavy: true,
          error: error,
        );
    String? six(TextEditingController text) =>
        _checked && !_isPin(text.text) ? t.pinWrong : null;
    return _Night(
      title: t.newPinTitle,
      subtitle: t.newPinBody,
      error: flow.error == 'credentials_invalid'
          ? 'current_pin_wrong'
          : flow.error,
      fields: [
        if (flow.pin == null) pin(t.currentPin, _current, six(_current)),
        pin(t.newPin, _next, six(_next)),
        pin(
          t.repeatPin,
          _again,
          _checked && _again.text != _next.text ? t.pinDifferent : null,
        ),
      ],
      button: ThiyabiButton(
        label: t.save,
        onPressed: flow.busy ? null : () => _submit(flow.pin),
      ),
    );
  }
}
