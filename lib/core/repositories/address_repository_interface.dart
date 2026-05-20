import '../../models/address_model.dart';

abstract class IAddressRepository {
  Stream<List<AddressModel>> getAddresses(String userId);
  Future<void> addAddress(String userId, AddressModel address);
  Future<void> updateAddress(String userId, AddressModel address);
  Future<void> deleteAddress(String userId, String addressId);
}
