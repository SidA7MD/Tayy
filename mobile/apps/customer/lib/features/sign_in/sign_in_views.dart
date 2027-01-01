import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:thiyabi_api/session/session.dart';
import 'package:thiyabi_api/thiyabi_api.dart';
import 'package:thiyabi_core/thiyabi_core.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../words.dart';
import '../start/start_check.dart';
import 'sign_in_controller.dart';

/// Eight local digits starting with 2, 3 or 4 become +222…
String? mauritanianPhone(String typed) {
  final digits = typed.replaceAll(RegExp(r'\D'), '');
  return RegExp(r'^[234]\d{7}$').hasMatch(digits) ? '+222$digits' : null;
}

/// The navy header with the way back, and the cream sheet with the fields.
class _Page extends StatelessWidget {
  const _Page({
    required this.title,
    required this.children,
    this.subtitle,
    this.bottom,
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) => ThiyabiScreen(
    header: ThiyabiStepHeader(
      title: title,
      subtitle: subtitle,
      back: (
        label: L10n.of(context).goBack,
        onPressed: () =>
            context.canPop() ? context.pop() : context.go('/welcome'),
      ),
    ),
    bottom: bottom,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );
}

class _Error extends StatelessWidget {
  const _Error(this.code);

  final String? code;

  @override
  Widget build(BuildContext context) => code == null
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsetsDirectional.only(top: 12),
          child: Semantics(
            liveRegion: true,
            child: Text(
              refusal(L10n.of(context), code!),
              style: thiyabiText(
                14,
                FontWeight.w400,
                color: ThiyabiColors.error,
              ),
            ),
          ),
        );
}

/// Screen 1, الترحيب.
class WelcomeView extends ConsumerWidget {
  const WelcomeView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L10n.of(context);
    Text big(String text, Color color) =>
        Text(text, style: thiyabiText(29, FontWeight.w700, color: color));
    return ThiyabiNight(
      foot: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ThiyabiButton(
            label: t.start,
            onPressed: () => context.push('/sign-up'),
          ),
          const SizedBox(height: 10),
          ThiyabiButton.outline(
            label: t.haveAccount,
            onNavy: true,
            onPressed: () => context.push('/sign-in'),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const ThiyabiLogo(),
              const Spacer(),
              ThiyabiLanguagePill(
                label: t.otherLanguage,
                onPressed: ref.read(localeProvider.notifier).toggle,
              ),
            ],
          ),
          const SizedBox(height: 56),
          const Center(child: ThiyabiFolded()),
          const SizedBox(height: 48),
          big(t.welcomeTitle, Colors.white),
          big(t.welcomePromise, ThiyabiColors.amber),
          const SizedBox(height: 10),
          Text(
            t.welcomeBody,
            style: thiyabiText(
              15,
              FontWeight.w400,
              color: ThiyabiColors.onNavy,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}

class _PhoneField extends StatelessWidget {
  const _PhoneField({required this.controller, this.error});

  final TextEditingController controller;
  final String? error;

  @override
  Widget build(BuildContext context) => ThiyabiField(
    label: L10n.of(context).phone,
    controller: controller,
    error: error,
    keyboardType: TextInputType.phone,
    ltr: true,
    autofillHints: const [AutofillHints.telephoneNumberNational],
    prefix: '+222',
  );
}

/// Screen 2, تسجيل الدخول: the phone, then the code.
class PhoneView extends ConsumerStatefulWidget {
  const PhoneView({super.key});

  @override
  ConsumerState<PhoneView> createState() => _PhoneViewState();
}

class _PhoneViewState extends ConsumerState<PhoneView> {
  final _phone = TextEditingController();
  bool _phoneWrong = false;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final flow = ref.watch(signInProvider);
    return _Page(
      title: t.welcomeBack,
      subtitle: t.signInBody,
      bottom: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            t.newToThiyabi,
            style: thiyabiText(14, FontWeight.w400, color: ThiyabiColors.muted),
          ),
          TextButton(
            onPressed: () => context.pushReplacement('/sign-up'),
            child: Text(
              t.createAccount,
              style: thiyabiText(14, FontWeight.w600),
            ),
          ),
        ],
      ),
      children: [
        _PhoneField(
          controller: _phone,
          error: _phoneWrong ? t.phoneWrong : null,
        ),
        _Error(flow.error),
        const SizedBox(height: 16),
        ThiyabiButton(
          label: t.sendCode,
          onPressed: flow.busy
              ? null
              : () async {
                  final phone = mauritanianPhone(_phone.text);
                  setState(() => _phoneWrong = phone == null);
                  if (phone == null) return;
                  final sent = await ref
                      .read(signInProvider.notifier)
                      .requestCode(
                        phone: phone,
                        purpose: OtpRequestPurposeEnum.login,
                      );
                  if (sent && context.mounted) unawaited(context.push('/code'));
                },
        ),
      ],
    );
  }
}

/// Screen 3, إنشاء حساب. The terms box starts empty: consent must be an action.
class SignUpView extends ConsumerStatefulWidget {
  const SignUpView({super.key});

  @override
  ConsumerState<SignUpView> createState() => _SignUpViewState();
}

class _SignUpViewState extends ConsumerState<SignUpView> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  String? _zoneId;
  bool _accepted = false;
  bool _checked = false;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final flow = ref.watch(signInProvider);
    // Arriving from sign-in with a new phone: the phone is proven, only the form is left.
    final proven = flow.signupToken != null;
    final config = switch (ref.watch(startCheckProvider).value) {
      Ready(:final config) => config,
      _ => null,
    };
    final name = _name.text.trim();
    final phone = proven ? flow.phone : mauritanianPhone(_phone.text);
    final zones = ref.watch(zonesProvider);

    return _Page(
      title: t.createAccount,
      subtitle: proven ? t.newPhoneSignUp : t.signUpBody,
      bottom: ThiyabiButton(
        label: t.createMyAccount,
        onPressed: flow.busy
            ? null
            : () async {
                setState(() => _checked = true);
                if (name.isEmpty ||
                    phone == null ||
                    _zoneId == null ||
                    !_accepted) {
                  return;
                }
                final form = SignupForm(fullName: name, zoneId: _zoneId!);
                final controller = ref.read(signInProvider.notifier);
                if (proven) {
                  await controller.signUp(form);
                  return;
                }
                final sent = await controller.requestCode(
                  phone: phone,
                  purpose: OtpRequestPurposeEnum.signup,
                  form: form,
                );
                if (sent && context.mounted) unawaited(context.push('/code'));
              },
      ),
      children: [
        ThiyabiField(
          label: t.fullName,
          controller: _name,
          error: _checked && name.isEmpty ? t.nameRequired : null,
          autofillHints: const [AutofillHints.name],
        ),
        const SizedBox(height: 14),
        if (!proven) ...[
          _PhoneField(
            controller: _phone,
            error: _checked && phone == null ? t.phoneWrong : null,
          ),
          const SizedBox(height: 14),
        ],
        ThiyabiPicker<String>(
          label: t.district,
          hint: t.chooseDistrict,
          value: _zoneId,
          options: [
            for (final zone in zones.value ?? const <Zone>[])
              (
                value: zone.id,
                label: nameOf(t, zone.name),
                note: zone.isOpen ? null : t.districtSoon,
              ),
          ],
          onChanged: (id) => setState(() => _zoneId = id),
          error: _checked && _zoneId == null ? t.districtRequired : null,
        ),
        if (zones case AsyncError(:final error)) ...[
          _Error(ApiProblem.from(error).code),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: () => ref.invalidate(zonesProvider),
              child: Text(t.retry, style: ThiyabiText.name),
            ),
          ),
        ],
        const SizedBox(height: 10),
        Semantics(
          checked: _accepted,
          child: InkWell(
            borderRadius: ThiyabiRadius.control,
            onTap: () => setState(() => _accepted = !_accepted),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(vertical: 13),
              child: Row(
                children: [
                  ThiyabiTick(on: _accepted),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(t.acceptTerms, style: ThiyabiText.second),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_checked && !_accepted)
          Text(
            t.termsRequired,
            style: thiyabiText(13, FontWeight.w400, color: ThiyabiColors.error),
          ),
        if (config != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              style: TextButton.styleFrom(
                padding: const EdgeInsetsDirectional.only(start: 32, end: 8),
              ),
              onPressed: () => launchUrl(
                Uri.parse(config.termsUrl),
                mode: LaunchMode.externalApplication,
              ),
              child: Text(
                t.readTerms,
                style: thiyabiText(
                  13,
                  FontWeight.w600,
                ).copyWith(decoration: TextDecoration.underline),
              ),
            ),
          ),
        _Error(flow.error),
      ],
    );
  }
}

/// The code: as many boxes as the API says, always left to right; the last digit sends it.
class CodeView extends ConsumerStatefulWidget {
  const CodeView({super.key});

  @override
  ConsumerState<CodeView> createState() => _CodeViewState();
}

class _CodeViewState extends ConsumerState<CodeView> {
  final _code = TextEditingController();
  final _focus = FocusNode();
  Timer? _timer;
  int _wait = 0;

  @override
  void initState() {
    super.initState();
    _startWait();
  }

  void _startWait() {
    _wait = ref.read(signInProvider).challenge?.resendAfterSeconds ?? 30;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _wait = _wait > 0 ? _wait - 1 : 0);
      if (_wait == 0) timer.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _send(int length) async {
    final outcome = await ref.read(signInProvider.notifier).verify(_code.text);
    if (!mounted) return;
    switch (outcome) {
      case CodeOutcome.needsSignUp:
        context.go('/sign-up');
      case CodeOutcome.refused:
        _code.clear();
      case CodeOutcome.signedIn:
        break; // the router opens the app
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final flow = ref.watch(signInProvider);
    final challenge = flow.challenge;
    if (challenge == null) return const SizedBox.shrink();
    final length = challenge.codeLength;
    final phone = formatPhone(flow.phone ?? '');

    return _Page(
      title: t.codeTitle,
      subtitle: challenge.channel == OtpChallengeChannelEnum.sms
          ? t.codeSentSms(phone)
          : t.codeSentWhatsApp(phone),
      children: [
        const SizedBox(height: 4),
        // Digits read left to right even in Arabic; one hidden field takes typing, paste and the keyboard's suggestion.
        Directionality(
          textDirection: TextDirection.ltr,
          child: Stack(
            children: [
              Opacity(
                opacity: 0,
                child: TextField(
                  key: const Key('code'),
                  controller: _code,
                  focusNode: _focus,
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  maxLength: length,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (value) {
                    setState(() {});
                    if (value.length == length && !flow.busy) _send(length);
                  },
                ),
              ),
              GestureDetector(
                onTap: _focus.requestFocus,
                child: Row(
                  children: [
                    for (var i = 0; i < length; i++)
                      Expanded(
                        child: Container(
                          height: 58,
                          margin: EdgeInsetsDirectional.only(
                            end: i == length - 1 ? 0 : 10,
                          ),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: ThiyabiColors.card,
                            borderRadius: ThiyabiRadius.control,
                            border: Border.all(
                              color: i == _code.text.length
                                  ? ThiyabiColors.navy
                                  : ThiyabiColors.line,
                              width: i == _code.text.length ? 1.3 : 1,
                            ),
                          ),
                          child: Text(
                            i < _code.text.length ? _code.text[i] : '',
                            style: thiyabiText(24, FontWeight.w700),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        _Error(flow.error),
        const SizedBox(height: 12),
        if (flow.busy) const Center(child: CircularProgressIndicator()),
        TextButton(
          onPressed: _wait > 0 || flow.busy
              ? null
              : () async {
                  if (await ref.read(signInProvider.notifier).resend()) {
                    _code.clear();
                    _startWait();
                  }
                },
          child: Text(
            _wait > 0 ? t.resendIn(_wait) : t.resend,
            style: _wait > 0 ? ThiyabiText.second : ThiyabiText.name,
          ),
        ),
      ],
    );
  }
}
