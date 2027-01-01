import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thiyabi_api/session/session.dart';
import 'package:thiyabi_api/thiyabi_api.dart';

import '../../providers.dart';

/// The only one that asks the API about saved addresses.
class AddressesRepository {
  const AddressesRepository(this._session);

  final ThiyabiSession _session;

  CustomerAccountApi get _api => _session.api.getCustomerAccountApi();

  /// The default one first.
  Future<List<Address>> all() async => (await _api.listAddresses()).data!;

  /// Without [id], a new one.
  Future<Address> save(AddressInput address, {String? id}) async => id == null
      ? (await _api.createAddress(addressInput: address)).data!
      : (await _api.updateAddress(addressId: id, addressInput: address)).data!;

  Future<void> remove(String id) => _api.deleteAddress(addressId: id);
}

final addressesRepositoryProvider = Provider<AddressesRepository>(
  (ref) => AddressesRepository(ref.watch(sessionProvider)),
);
