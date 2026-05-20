import 'package:flutter/material.dart';
import '../models/address_model.dart';
import '../core/repositories/address_repository_interface.dart';
import 'dart:async';

class AddressProvider with ChangeNotifier {
  final IAddressRepository _addressRepository;
  List<AddressModel> _addresses = [];
  bool _isLoading = false;
  String? _errorMessage;
  StreamSubscription? _addressesSubscription;

  AddressProvider(this._addressRepository);

  List<AddressModel> get addresses => _addresses;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  @override
  void dispose() {
    _addressesSubscription?.cancel();
    super.dispose();
  }

  void fetchAddresses(String userId) {
    if (userId.isEmpty) {
      _addresses = [];
      notifyListeners();
      return;
    }
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    _addressesSubscription?.cancel();
    _addressesSubscription = _addressRepository.getAddresses(userId).listen(
      (addressList) {
        _addresses = addressList;
        _isLoading = false;
        notifyListeners();
      },
      onError: (error) {
        _errorMessage = error.toString();
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  Future<void> addAddress(String userId, AddressModel address) async {
    try {
      await _addressRepository.addAddress(userId, address);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateAddress(String userId, AddressModel address) async {
    try {
      await _addressRepository.updateAddress(userId, address);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteAddress(String userId, String addressId) async {
    try {
      await _addressRepository.deleteAddress(userId, addressId);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }
}
