import 'package:flutter/material.dart';
import '../models/payment_method_model.dart';
import '../core/repositories/payment_method_repository_interface.dart';
import 'dart:async';

class PaymentMethodProvider with ChangeNotifier {
  final IPaymentMethodRepository _paymentMethodRepository;
  List<PaymentMethodModel> _paymentMethods = [];
  bool _isLoading = false;
  String? _errorMessage;
  StreamSubscription? _subscription;

  PaymentMethodProvider(this._paymentMethodRepository);

  List<PaymentMethodModel> get paymentMethods => _paymentMethods;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  void fetchPaymentMethods(String userId) {
    if (userId.isEmpty) {
      _paymentMethods = [];
      notifyListeners();
      return;
    }
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    _subscription?.cancel();
    _subscription = _paymentMethodRepository.getPaymentMethods(userId).listen(
      (list) {
        _paymentMethods = list;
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

  Future<void> addPaymentMethod(String userId, PaymentMethodModel paymentMethod) async {
    try {
      await _paymentMethodRepository.addPaymentMethod(userId, paymentMethod);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deletePaymentMethod(String userId, String paymentId) async {
    try {
      await _paymentMethodRepository.deletePaymentMethod(userId, paymentId);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }
}
