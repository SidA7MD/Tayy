import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thiyabi_api/session/session.dart';
import 'package:thiyabi_api/thiyabi_api.dart';
import 'package:thiyabi_core/thiyabi_core.dart';

import '../../config.dart';
import '../../providers.dart';

/// What the app may show after asking the server at start (getPublicConfig, task 1.12).
sealed class StartState {
  const StartState();
}

class Ready extends StartState {
  const Ready(this.config);
  final PublicConfig config;
}

class UnderMaintenance extends StartState {
  const UnderMaintenance(this.message);
  final Name? message;
}

class UpdateRequired extends StartState {
  const UpdateRequired();
}

class Offline extends StartState {
  const Offline();
}

class Failed extends StartState {
  const Failed(this.problem);
  final ApiProblem problem;
}

/// Decides; the views only draw. Changing the setting on the server shows each screen at the next start.
class StartCheck extends AsyncNotifier<StartState> {
  @override
  Future<StartState> build() => _check();

  Future<void> retry() async {
    state = const AsyncLoading();
    state = AsyncData(await _check());
  }

  Future<StartState> _check() async {
    try {
      final config =
          (await ref.read(sessionProvider).api.getPublicApi().getPublicConfig())
              .data!;
      if (config.maintenance) {
        return UnderMaintenance(config.maintenanceMessage);
      }
      final platform = defaultTargetPlatform == TargetPlatform.iOS
          ? 'ios'
          : 'android';
      if (isOlderThan(
        appVersion,
        minimumFor(config.minVersion, app: 'customer', platform: platform),
      )) {
        return const UpdateRequired();
      }
      return Ready(config);
    } catch (error) {
      final problem = ApiProblem.from(error);
      return problem.offline ? const Offline() : Failed(problem);
    }
  }
}

final startCheckProvider = AsyncNotifierProvider<StartCheck, StartState>(
  StartCheck.new,
);
