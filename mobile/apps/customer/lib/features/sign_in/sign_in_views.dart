import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tayy_api/session/session.dart';
import 'package:tayy_api/tayy_api.dart';
import 'package:tayy_core/tayy_core.dart';
import 'package:tayy_ui/tayy_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../start/start_check.dart';
import 'sign_in_controller.dart';

/// The words for a refusal, from the API's code.
String refusal(L10n t, String code) => switch (code) {
  'otp_invalid' => t.error_otp_invalid,
  'otp_expired' => t.error_otp_expired,
  'otp_attempts_exhausted' => t.error_otp_attempts_exhausted,
  'rate_limited' => t.error_rate_limited,
  'phone_blocked' => t.error_phone_blocked,
  'signup_token_invalid' => t.error_signup_token_invalid,
  'terms_outdated' => t.error_terms_outdated,
  'validation_failed' => t.error_validation_failed,
  'offline' => t.error_offline,
  _ => t.errorBody,
};

/// Eight local digits starting with 2, 3 or 4 become +222…
String? mauritanianPhone(String typed) {
  final digits = typed.replaceAll(RegExp(r'\D'), '');
  return RegExp(r'^[234]\d{7}$').hasMatch(digits) ? '+222$digits' : null;
}

class _Page extends ConsumerWidget {
  const _Page({required this.children, this.back = true});

  final List<Widget> children;
  final bool back;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: TayyColors.page,
        elevation: 0,
        automaticallyImplyLeading: back,
        actions: [
          TextButton(
            onPressed: ref.read(localeProvider.notifier).toggle,
            child: Text(L10n.of(context).otherLanguage, style: TayyText.name),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(24, 8, 24, 24),
          children: children,
        ),
      ),
    );
  }
}

class _Error extends StatelessWidget {
  const _Error(this.code);

  final String? code;

  @override
  Widget build(BuildContext context) => code == null
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsetsDirectional.only(top: 12),
          child: Text(
            refusal(L10n.of(context), code!),
            style: tayyText(14, FontWeight.w400, color: TayyColors.error),
          ),
        );
}

/// Screen 1, الترحيب.
class WelcomeView extends ConsumerWidget {
  const WelcomeView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L10n.of(context);
    return _Page(
      back: false,
      children: [
        const SizedBox(height: 80),
        Text(
          'طيّ',
          style: tayyText(56, FontWeight.w700),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Text(t.tagline, style: TayyText.body, textAlign: TextAlign.center),
        const SizedBox(height: 120),
        TayyButton(label: t.signIn, onPressed: () => context.push('/sign-in')),
        const SizedBox(height: 12),
        TayyButton.outline(
          label: t.createAccount,
          onPressed: () => context.push('/sign-up'),
        ),
      ],
    );
  }
}

class _PhoneField extends StatelessWidget {
  const _PhoneField({required this.controller, this.error});

  final TextEditingController controller;
  final String? error;

  @override
  Widget build(BuildContext context) => TayyField(
    label: L10n.of(context).phone,
    controller: controller,
    error: error,
    keyboardType: TextInputType.phone,
    ltr: true,
    autofillHints: const [AutofillHints.telephoneNumberNational],
    prefix: '+222 ',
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
      children: [
        Text(t.signIn, style: TayyText.title),
        const SizedBox(height: 24),
        _PhoneField(
          controller: _phone,
          error: _phoneWrong ? t.phoneWrong : null,
        ),
        _Error(flow.error),
        const SizedBox(height: 24),
        TayyButton(
          label: t.continueButton,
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
    final language = ref.watch(localeProvider).languageCode;
    // Arriving from sign-in with a new phone: the phone is proven, only the form is left.
    final proven = flow.signupToken != null;
    final config = switch (ref.watch(startCheckProvider).value) {
      Ready(:final config) => config,
      _ => null,
    };
    final name = _name.text.trim();
    final phone = proven ? flow.phone : mauritanianPhone(_phone.text);

    return _Page(
      children: [
        Text(t.createAccount, style: TayyText.title),
        if (proven) ...[
          const SizedBox(height: 8),
          Text(t.newPhoneSignUp, style: TayyText.second),
        ],
        const SizedBox(height: 24),
        TayyField(
          label: t.fullName,
          controller: _name,
          error: _checked && name.isEmpty ? t.nameRequired : null,
          autofillHints: const [AutofillHints.name],
        ),
        const SizedBox(height: 16),
        if (!proven) ...[
          _PhoneField(
            controller: _phone,
            error: _checked && phone == null ? t.phoneWrong : null,
          ),
          const SizedBox(height: 16),
        ],
        Text(t.district, style: TayyText.name),
        const SizedBox(height: 8),
        switch (ref.watch(zonesProvider)) {
          AsyncData(:final value) => Column(
            children: [
              for (final zone in value)
                Padding(
                  padding: const EdgeInsetsDirectional.only(bottom: 8),
                  child: TayyCard(
                    selected: _zoneId == zone.id,
                    onTap: () => setState(() => _zoneId = zone.id),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            language == 'ar' ? zone.name.ar : zone.name.fr,
                            style: TayyText.body,
                          ),
                        ),
                        if (!zone.isOpen)
                          TayyBadge(
                            label: t.districtSoon,
                            tone: BadgeTone.amber,
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          AsyncError(:final error) => _Error(ApiProblem.from(error).code),
          _ => const LinearProgressIndicator(),
        },
        if (_checked && _zoneId == null)
          Text(
            t.districtRequired,
            style: tayyText(13, FontWeight.w400, color: TayyColors.error),
          ),
        const SizedBox(height: 8),
        CheckboxListTile(
          value: _accepted,
          onChanged: (value) => setState(() => _accepted = value ?? false),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsetsDirectional.zero,
          title: Text(t.acceptTerms, style: TayyText.body),
          subtitle: _checked && !_accepted
              ? Text(
                  t.termsRequired,
                  style: tayyText(13, FontWeight.w400, color: TayyColors.error),
                )
              : null,
        ),
        if (config != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: () => launchUrl(
                Uri.parse(config.termsUrl),
                mode: LaunchMode.externalApplication,
              ),
              child: Text(t.readTerms),
            ),
          ),
        _Error(flow.error),
        const SizedBox(height: 16),
        TayyButton(
          label: t.continueButton,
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
      children: [
        Text(t.codeTitle, style: TayyText.title),
        const SizedBox(height: 8),
        Text(
          challenge.channel == OtpChallengeChannelEnum.sms
              ? t.codeSentSms(phone)
              : t.codeSentWhatsApp(phone),
          style: TayyText.second,
        ),
        const SizedBox(height: 32),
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
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < length; i++)
                      Container(
                        width: 52,
                        height: 60,
                        margin: const EdgeInsetsDirectional.symmetric(
                          horizontal: 5,
                        ),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: TayyColors.card,
                          borderRadius: TayyRadius.control,
                          border: Border.all(
                            color: i == _code.text.length
                                ? TayyColors.navy
                                : TayyColors.line,
                            width: i == _code.text.length ? 1.5 : 1,
                          ),
                        ),
                        child: Text(
                          i < _code.text.length ? _code.text[i] : '',
                          style: TayyText.amount,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        _Error(flow.error),
        const SizedBox(height: 24),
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
          child: Text(_wait > 0 ? t.resendIn(_wait) : t.resend),
        ),
      ],
    );
  }
}
