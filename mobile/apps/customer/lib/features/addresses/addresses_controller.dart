import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thiyabi_api/session/session.dart';
import 'package:thiyabi_api/thiyabi_api.dart';

import '../home/home_controller.dart';
import 'addresses_repository.dart';

/// The saved addresses, the default one first.
class AddressesController extends AsyncNotifier<List<Address>> {
  @override
  Future<List<Address>> build() => ref.watch(addressesRepositoryProvider).all();

  /// The saved address, or the API's code when it refuses.
  Future<({Address? address, String? error})> save(
    AddressInput input, {
    String? id,
  }) async {
    try {
      final saved = await ref
          .read(addressesRepositoryProvider)
          .save(input, id: id);
      await _readAgain();
      return (address: saved, error: null);
    } catch (error) {
      return (address: null, error: ApiProblem.from(error).code);
    }
  }

  /// Null when it is gone, else the API's code.
  Future<String?> remove(String id) async {
    try {
      await ref.read(addressesRepositoryProvider).remove(id);
      await _readAgain();
      return null;
    } catch (error) {
      return ApiProblem.from(error).code;
    }
  }

  /// The API decides which one is the default now, so the list is read again before the screen closes.
  Future<void> _readAgain() async {
    if (!ref.mounted) return;
    ref
      ..invalidate(homeProvider)
      ..invalidateSelf();
    try {
      await future;
    } catch (_) {
      // Saved all the same: the list shows its own "try again".
    }
  }
}

final addressesProvider =
    AsyncNotifierProvider.autoDispose<AddressesController, List<Address>>(
      AddressesController.new,
      retry: (_, _) => null, // the screen has its own "try again"
    );
