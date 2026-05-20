import 'dart:async';
import 'package:flutter/material.dart';
import '../models/cart_item.dart';
import '../services/cart_service.dart';

class CartProvider extends ChangeNotifier {
  final CartService _cartService = CartService();

  List<CartItemModel> _cartItems = [];
  String? _userId;
  StreamSubscription<List<CartItemModel>>? _cartSubscription;

  List<CartItemModel> get cartItems => List.unmodifiable(_cartItems);

  int get totalCartItems =>
      _cartItems.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal =>
      _cartItems.fold(0.0, (sum, item) => sum + item.itemTotal);

  // Alias kept for any widget still using totalAmount
  double get totalAmount => subtotal;

  bool get isEmpty => _cartItems.isEmpty;

  void init(String userId) {
    if (userId.isEmpty) {
      if (_userId == null && _cartSubscription == null && _cartItems.isEmpty) return;
      _reset();
      return;
    }
    if (_userId == userId && _cartSubscription != null) return;
    _userId = userId;

    debugPrint('[CartProvider] Initializing for user: $userId');

    _cartSubscription?.cancel();
    _cartSubscription = _cartService.getCartStream(userId).listen(
      (items) {
        debugPrint('[CartProvider] Stream update: ${items.length} items');
        _cartItems = items;
        notifyListeners();
      },
      onError: (e) {
        debugPrint('[CartProvider] Stream error: $e');
      },
    );
  }

  void _reset() {
    _userId = null;
    _cartSubscription?.cancel();
    _cartSubscription = null;
    _cartItems = [];
    notifyListeners();
  }

  @override
  void dispose() {
    _cartSubscription?.cancel();
    super.dispose();
  }

  Future<void> addItem(CartItemModel item) async {
    if (_userId == null || _userId!.isEmpty) {
      debugPrint('[CartProvider] addItem called but _userId is null/empty!');
      return;
    }

    debugPrint('[CartProvider] addItem: ${item.name} (${item.productId})');

    // Optimistic update — find existing item and increase qty, or add new
    final existingIndex = _cartItems.indexWhere(
      (i) => i.productId == item.productId && i.selectedSize == item.selectedSize,
    );

    if (existingIndex >= 0) {
      final existing = _cartItems[existingIndex];
      final updated = existing.copyWith(quantity: existing.quantity + item.quantity);
      final newList = [..._cartItems];
      newList[existingIndex] = updated;
      _cartItems = newList;
    } else {
      _cartItems = [..._cartItems, item];
    }
    notifyListeners();

    // Sync to Firestore in background
    try {
      await _cartService.addToCart(_userId!, item);
      debugPrint('[CartProvider] Item synced to Firestore successfully');
    } catch (e) {
      debugPrint('[CartProvider] Firestore sync error: $e');
      // Don't revert — keep optimistic state so user can still see the item
    }
  }

  Future<void> updateQuantity(String itemDocId, int newQuantity) async {
    if (_userId == null) return;

    // Optimistic update
    if (newQuantity <= 0) {
      _cartItems = _cartItems.where((i) => i.id != itemDocId).toList();
    } else {
      _cartItems = _cartItems.map((i) {
        return i.id == itemDocId ? i.copyWith(quantity: newQuantity) : i;
      }).toList();
    }
    notifyListeners();

    try {
      await _cartService.updateQuantity(_userId!, itemDocId, newQuantity);
    } catch (e) {
      debugPrint('[CartProvider] updateQuantity error: $e');
    }
  }

  Future<void> removeItem(String itemDocId) async {
    if (_userId == null) return;

    // Optimistic update
    final removed = _cartItems.firstWhere(
      (i) => i.id == itemDocId,
      orElse: () => CartItemModel(
        id: '', productId: '', name: '', selectedSize: '', price: 0, image: '',
      ),
    );
    _cartItems = _cartItems.where((i) => i.id != itemDocId).toList();
    notifyListeners();

    try {
      await _cartService.removeItem(_userId!, itemDocId);
    } catch (e) {
      debugPrint('[CartProvider] removeItem error: $e');
      if (removed.id.isNotEmpty) {
        _cartItems = [..._cartItems, removed];
        notifyListeners();
      }
    }
  }

  Future<void> clearCart() async {
    if (_userId == null) return;

    final backup = [..._cartItems];
    _cartItems = [];
    notifyListeners();

    try {
      await _cartService.clearCart(_userId!);
    } catch (e) {
      debugPrint('[CartProvider] clearCart error: $e');
      _cartItems = backup;
      notifyListeners();
    }
  }

  void increaseQuantity(CartItemModel item) {
    updateQuantity(item.id, item.quantity + 1);
  }

  void decreaseQuantity(CartItemModel item) {
    updateQuantity(item.id, item.quantity - 1);
  }
}
