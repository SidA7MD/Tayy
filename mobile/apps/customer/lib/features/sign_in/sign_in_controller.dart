import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thiyabi_api/session/session.dart';
import 'package:thiyabi_api/thiyabi_api.dart';

import '../../config.dart';
import '../../providers.dart';
import '../start/start_check.dart';

/// Signed in or not. Set at start from secure storage; turned off when the server signs this phone out.
class SignedIn extends Notifier<bool> {
  @override
  bool build() {
    final subscription = ref.read(sessionProvider).signedOut.listen((_) {
      state = false;
      // The next person on this phone never sees the booking the last one started.
      ref.read(preferencesProvider).setBookingDraft(null).ignore();
    });
    ref.onDispose(subscription.cancel);
    return ref.watch(initialSignedInProvider);
  }

  void set(bool value) => state = value;
}

final initialSignedInProvider = Provider<bool>((ref) => false);
final signedInProvider = NotifierProvider<SignedIn, bool>(SignedIn.new);

/// What sign-up asks before the code: the name and the district.
class SignupForm {
  const SignupForm({required this.fullName, required this.zoneId});

  final String fullName;
  final String zoneId;
}

enum CodeOutcome { signedIn, needsSignUp, refused }

/// One sign-in or sign-up, from the phone number to the tokens.
class SignInFlow {
  const SignInFlow({
    this.phone,
    this.purpose,
    this.form,
    this.challenge,
    this.signupToken,
    this.busy = false,
    this.error,
  });

  final String? phone;
  final OtpRequestPurposeEnum? purpose;
  final SignupForm? form;
  final OtpChallenge? challenge;

  /// Set when a new phone verified its code from sign-in: sign-up finishes with it, without a second code.
  final String? signupToken;
  final bool busy;

  /// The API's code of the last refusal, translated by the screen.
  final String? error;

  SignInFlow copy({
    String? phone,
    OtpRequestPurposeEnum? purpose,
    SignupForm? form,
    OtpChallenge? challenge,
    String? signupToken,
    bool? busy,
    String? error,
  }) => SignInFlow(
    phone: phone ?? this.phone,
    purpose: purpose ?? this.purpose,
    form: form ?? this.form,
    challenge: challenge ?? this.challenge,
    signupToken: signupToken ?? this.signupToken,
    busy: busy ?? this.busy,
    error: error,
  );
}

class SignInController extends Notifier<SignInFlow> {
  @override
  SignInFlow build() => const SignInFlow();

  ThiyabiSession get _session => ref.read(sessionProvider);

  /// Asks for a code. The answer looks the same whether the phone has an account or not.
  Future<bool> requestCode({
    required String phone,
    required OtpRequestPurposeEnum purpose,
    SignupForm? form,
  }) async {
    state = state.copy(phone: phone, purpose: purpose, form: form, busy: true);
    try {
      final challenge = (await _session.api.getSignInApi().requestOtp(
        otpRequest: OtpRequest(phone: phone, purpose: purpose),
      )).data!;
      state = state.copy(challenge: challenge, busy: false);
      return true;
    } catch (error) {
      state = state.copy(busy: false, error: ApiProblem.from(error).code);
      return false;
    }
  }

  Future<bool> resend() => requestCode(
    phone: state.phone!,
    purpose: state.purpose!,
    form: state.form,
  );

  /// Checks the code. A known customer is signed in; a new phone finishes sign-up, with the form if it has one.
  Future<CodeOutcome> verify(String code) async {
    state = state.copy(busy: true);
    try {
      final result = (await _session.api.getSignInApi().verifyOtp(
        otpVerify: OtpVerify(
          challengeId: state.challenge!.challengeId,
          code: code,
          device: _device,
        ),
      )).data!;
      if (result.outcome == OtpResultOutcomeEnum.signedIn &&
          result.tokens != null) {
        await _signedIn(result.tokens!);
        return CodeOutcome.signedIn;
      }
      state = state.copy(signupToken: result.signupToken, busy: false);
      if (state.form case final form?) {
        return await signUp(form) ? CodeOutcome.signedIn : CodeOutcome.refused;
      }
      return CodeOutcome.needsSignUp;
    } catch (error) {
      state = state.copy(busy: false, error: ApiProblem.from(error).code);
      return CodeOutcome.refused;
    }
  }

  /// Creates the account with the proof of the phone, then signs in.
  Future<bool> signUp(SignupForm form) async {
    final config = switch (ref.read(startCheckProvider).value) {
      Ready(:final config) => config,
      _ => null,
    };
    state = state.copy(form: form, busy: true);
    try {
      final tokens = (await _session.api.getSignInApi().signUp(
        signup: Signup(
          signupToken: state.signupToken!,
          fullName: form.fullName,
          zoneId: form.zoneId,
          acceptedTermsVersion: config?.termsVersion ?? '',
          locale: ref.read(localeProvider).languageCode == 'fr'
              ? SignupLocaleEnum.fr
              : SignupLocaleEnum.ar,
          device: _device,
        ),
      )).data!;
      await _signedIn(tokens);
      return true;
    } catch (error) {
      state = state.copy(busy: false, error: ApiProblem.from(error).code);
      return false;
    }
  }

  Future<void> _signedIn(Tokens tokens) async {
    await _session.begin(tokens);
    state = const SignInFlow();
    ref.read(signedInProvider.notifier).set(true);
  }

  static Device get _device => defaultTargetPlatform == TargetPlatform.iOS
      ? Device(
          name: 'iPhone',
          platform: DevicePlatformEnum.ios,
          appVersion: appVersion,
        )
      : Device(
          name: 'Android',
          platform: DevicePlatformEnum.android,
          appVersion: appVersion,
        );
}

final signInProvider = NotifierProvider<SignInController, SignInFlow>(
  SignInController.new,
);

/// Zones for the sign-up screen.
final zonesProvider = FutureProvider<List<Zone>>(
  (ref) async =>
      (await ref.read(sessionProvider).api.getPublicApi().listZones()).data!,
);
