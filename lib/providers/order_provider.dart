import 'dart:async';
import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../models/cart_item.dart';
import '../services/checkout_service.dart';
import '../services/order_service.dart';

class OrderProvider with ChangeNotifier {
  final CheckoutService _checkoutService = CheckoutService();
  final OrderService _orderService = OrderService();

  List<OrderModel> _orders = [];
  bool _isLoading = false;
  String? _errorMessage;
  StreamSubscription<List<OrderModel>>? _ordersSubscription;

  List<OrderModel> get orders => List.unmodifiable(_orders);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  @override
  void dispose() {
    _ordersSubscription?.cancel();
    super.dispose();
  }

  // ── Place order ─────────────────────────────────────────────────────────────

  /// Returns the new OrderModel on success, null on failure (errorMessage is set).
  Future<OrderModel?> placeOrder({
    required String userId,
    required List<CartItemModel> items,
    required String address,
    required String phone,
    required String paymentMethod,
    String? cardNumber,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // 1. Simulate payment — throws on validation failure
      await _checkoutService.simulatePayment(
        paymentMethod: paymentMethod,
        amount: _checkoutService.calculateTotal(items),
        cardNumber: cardNumber,
      );

      // 2. Create order + clear cart atomically
      final order = await _checkoutService.placeOrder(
        userId: userId,
        items: items,
        address: address,
        phone: phone,
        paymentMethod: paymentMethod,
      );

      return order;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ── Order Actions ───────────────────────────────────────────────────────────

  Future<void> cancelOrder(String orderId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _orderService.cancelOrder(orderId);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> returnOrder(String orderId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _orderService.returnOrder(orderId);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ── Validation Accessors ───────────────────────────────────────────────────

  bool canCancel(OrderModel order) => _orderService.canCancel(order);
  bool canReturn(OrderModel order) => _orderService.canReturn(order);

  // ── Fetch orders ────────────────────────────────────────────────────────────

  void fetchOrders(String userId) {
    if (userId.isEmpty) {
      if (_orders.isEmpty && _ordersSubscription == null) return;
      _orders = [];
      _ordersSubscription?.cancel();
      _ordersSubscription = null;
      notifyListeners();
      return;
    }

    _ordersSubscription?.cancel();
    _ordersSubscription = _orderService.getUserOrdersStream(userId).listen(
      (ordersList) {
        _orders = ordersList;
        notifyListeners();
      },
      onError: (error) {
        _errorMessage = error.toString();
        notifyListeners();
      },
    );
  }
}
