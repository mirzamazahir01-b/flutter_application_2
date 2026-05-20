import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cart_item.dart';
import '../models/order_model.dart';
import '../services/cart_service.dart';
import '../services/order_service.dart';

/// Encapsulates all checkout logic:
///  - Calculates totals
///  - Simulates payment processing
///  - Creates the order document atomically
///  - Clears the cart via CartService on success
class CheckoutService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final CartService _cartService = CartService();

  // ── Pricing helpers ─────────────────────────────────────────────────────────

  double calculateSubtotal(List<CartItemModel> items) {
    return items.fold(0.0, (acc, item) => acc + item.itemTotal);
  }

  /// Shipping is always free in this store.
  double calculateShipping(double subtotal) => 0.0;

  double calculateTotal(List<CartItemModel> items) {
    final subtotal = calculateSubtotal(items);
    return subtotal + calculateShipping(subtotal);
  }

  // ── Payment simulation ───────────────────────────────────────────────────────

  /// Simulates a payment gateway call.
  /// Returns true on success; throws on failure so the caller can catch.
  Future<bool> simulatePayment({
    required String paymentMethod,
    required double amount,
    String? cardNumber,
  }) async {
    // Simulate network latency
    await Future.delayed(const Duration(milliseconds: 800));

    if (amount <= 0) {
      throw Exception('Invalid order amount.');
    }

    // For card payments, do a minimal surface-level validation
    if (paymentMethod == 'Card') {
      if (cardNumber == null || cardNumber.replaceAll(' ', '').length < 12) {
        throw Exception('Invalid card number.');
      }
    }

    // Always succeeds in simulation — replace with real gateway call here
    return true;
  }

  // ── Order creation ───────────────────────────────────────────────────────────

  /// Creates an order document at orders/{orderId} with a Firestore-generated ID,
  /// then clears the cart atomically in a batch — no partial writes.
  Future<OrderModel> placeOrder({
    required String userId,
    required List<CartItemModel> items,
    required String address,
    required String phone,
    required String paymentMethod,
  }) async {
    if (items.isEmpty) throw Exception('Cart is empty.');

    final subtotal = calculateSubtotal(items);
    final total = calculateTotal(items);

    // Generate a Firestore doc reference first (gives us the ID before writing)
    final orderRef = _firestore.collection('orders').doc();

    final now = DateTime.now();
    final deliveryDate = OrderService.computeDeliveryDate(now);

    final order = OrderModel(
      orderId: orderRef.id,
      userId: userId,
      items: items,
      subtotal: subtotal,
      shipping: 0.0,
      totalAmount: total,
      address: address,
      phone: phone,
      paymentMethod: paymentMethod,
      status: 'Processing',
      createdAt: now,
      deliveryDate: deliveryDate,
    );

    // Use a Firestore batch: write order + clear cart atomically
    final batch = _firestore.batch();

    // 1. Write the order
    batch.set(orderRef, order.toMap());

    // 2. Delete all cart items
    final cartSnapshot = await _cartService.getCartRef(userId).get();
    for (final doc in cartSnapshot.docs) {
      batch.delete(doc.reference);
    }

    await batch.commit();

    return order;
  }
}
