import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/repositories/address_repository_interface.dart';
import '../../models/address_model.dart';

class AddressRepository implements IAddressRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Stream<List<AddressModel>> getAddresses(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('addresses')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => AddressModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  @override
  Future<void> addAddress(String userId, AddressModel address) async {
    final docRef = _firestore
        .collection('users')
        .doc(userId)
        .collection('addresses')
        .doc();
    
    final newAddress = AddressModel(
      addressId: docRef.id,
      userId: userId,
      type: address.type,
      name: address.name,
      phone: address.phone,
      addressLine: address.addressLine,
      city: address.city,
      isDefault: address.isDefault,
    );

    await docRef.set(newAddress.toMap());
  }

  @override
  Future<void> updateAddress(String userId, AddressModel address) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('addresses')
        .doc(address.addressId)
        .update(address.toMap());
  }

  @override
  Future<void> deleteAddress(String userId, String addressId) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('addresses')
        .doc(addressId)
        .delete();
  }
}
