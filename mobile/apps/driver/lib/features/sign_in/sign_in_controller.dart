import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thiyabi_api/session/session.dart';
import 'package:thiyabi_api/thiyabi_api.dart';

import '../../config.dart';
import '../../providers.dart';
import '../day/day_controller.dart';

/// Signed out, signed in with a PIN that was handed over, or in.
enum Access { signedOut, newPin, signedIn }

class AccessNotifier extends Notifier<Access> {
  @override
  Access build() {
    final subscription = ref
        .read(sessionProvider)
        .signedOut
        .listen((_) => state = Access.signedOut);
    ref.onDispose(subscription.cancel);
    return ref.watch(initialSignedInProvider)
        ? Access.signedIn
        : Access.signedOut;
  }

  void set(Access value) => state = value;
}

final initialSignedInProvider = Provider<bool>((ref) => false);
final accessProvider = NotifierProvider<AccessNotifier, Access>(
  AccessNotifier.new,
);

class SignInState {
  const SignInState({this.busy = false, this.error, this.pin});

  final bool busy;

  /// The API's code of the last refusal, translated by the screen.
  final String? error;

  /// The PIN just typed, so that choosing a new one does not ask for it again. In memory only.
  final String? pin;
}

class SignInController extends Notifier<SignInState> {
  @override
  SignInState build() => const SignInState();

  Future<void> signIn(String phone, String pin) async {
    state = const SignInState(busy: true);
    final session = ref.read(sessionProvider);
    final preferences = ref.read(preferencesProvider);
    try {
      final result = (await session.api.getSignInApi().pinLogin(
        pinLogin: PinLogin(
          app: PinLoginAppEnum.driver,
          phone: phone,
          pin: pin,
          device: Device(
            name: 'Android',
            platform: DevicePlatformEnum.android,
            appVersion: appVersion,
          ),
        ),
      )).data!;
      await session.begin(result.tokens);
      // The same driver finds what he did before; another one starts from nothing.
      if (await preferences.driverPhone() != phone) {
        await ref.read(dayProvider.notifier).reset();
        await preferences.setDriverPhone(phone);
      }
      state = SignInState(pin: result.mustChangePin ? pin : null);
      ref
          .read(accessProvider.notifier)
          .set(result.mustChangePin ? Access.newPin : Access.signedIn);
    } catch (error) {
      state = SignInState(error: ApiProblem.from(error).code);
    }
  }

  Future<void> changePin(String current, String next) async {
    final typed = state.pin;
    state = SignInState(busy: true, pin: typed);
    try {
      await ref
          .read(sessionProvider)
          .api
          .getSignInApi()
          .changePin(
            pinChange: PinChange(currentPin: current, newPin: next),
          );
      state = const SignInState();
      ref.read(accessProvider.notifier).set(Access.signedIn);
    } catch (error) {
      state = SignInState(error: ApiProblem.from(error).code, pin: typed);
    }
  }
}

final signInProvider = NotifierProvider<SignInController, SignInState>(
  SignInController.new,
);
