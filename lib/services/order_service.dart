import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order_model.dart';

/// All order-related Firestore reads live here.
/// Writes are handled by CheckoutService (atomic batch with cart clear).
class OrderService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ── Streams ─────────────────────────────────────────────────────────────────

  /// Real-time stream of all orders for a user, newest first.
  Stream<List<OrderModel>> getUserOrdersStream(String userId) {
    return _firestore
        .collection('orders')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snap) {
      final orders = snap.docs
          .map((d) => OrderModel.fromMap(d.data(), d.id))
          .toList();
      // Sort locally to avoid index requirement
      orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return orders;
    });
  }

  /// Real-time stream filtered by a specific status.
  Stream<List<OrderModel>> getOrdersByStatus(String userId, String status) {
    return _firestore
        .collection('orders')
        .where('userId', isEqualTo: userId)
        .where('status', isEqualTo: status)
        .snapshots()
        .map((snap) {
      final orders = snap.docs
          .map((d) => OrderModel.fromMap(d.data(), d.id))
          .toList();
      // Sort locally to avoid index requirement
      orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return orders;
    });
  }

  /// One-shot fetch of a single order document.
  Future<OrderModel?> getOrderById(String orderId) async {
    final doc = await _firestore.collection('orders').doc(orderId).get();
    if (!doc.exists || doc.data() == null) return null;
    return OrderModel.fromMap(doc.data()!, doc.id);
  }

  // ── Status update ────────────────────────────────────────────────────────────

  /// Safely updates only the status field — no overwrite risk.
  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    await _firestore.collection('orders').doc(orderId).update({
      'status': status.label,
    });
  }

  /// Cancels an order. Validation must be handled before calling this (status == Processing).
  Future<void> cancelOrder(String orderId) async {
    await updateOrderStatus(orderId, OrderStatus.cancelled);
  }

  /// Returns an order. Validation must be handled before calling this (status == Delivered and within 7 days).
  Future<void> returnOrder(String orderId) async {
    await updateOrderStatus(orderId, OrderStatus.returned);
  }

  // ── Validation Helpers ──────────────────────────────────────────────────────

  /// Checks if an order can be cancelled (status must be Processing).
  bool canCancel(OrderModel order) {
    return OrderStatus.fromLabel(order.status) == OrderStatus.processing;
  }

  /// Checks if an order can be returned (status must be Delivered and within 7 days).
  bool canReturn(OrderModel order) {
    if (OrderStatus.fromLabel(order.status) != OrderStatus.delivered) {
      return false;
    }
    final now = DateTime.now();
    final sevenDaysAfterDelivery = order.deliveryDate.add(const Duration(days: 7));
    return now.isBefore(sevenDaysAfterDelivery);
  }

  // ── Delivery helpers ─────────────────────────────────────────────────────────

  /// Computes the expected delivery date: order date + 10 business days.
  static DateTime computeDeliveryDate(DateTime orderDate) {
    var date = orderDate;
    var daysAdded = 0;
    while (daysAdded < 10) {
      date = date.add(const Duration(days: 1));
      // Skip weekends
      if (date.weekday != DateTime.saturday &&
          date.weekday != DateTime.sunday) {
        daysAdded++;
      }
    }
    return date;
  }
}

// ── Status enum ───────────────────────────────────────────────────────────────

enum OrderStatus {
  processing('Processing'),
  shipped('Shipped'),
  delivered('Delivered'),
  cancelled('Cancelled'),
  returned('Returned');

  const OrderStatus(this.label);
  final String label;

  static OrderStatus fromLabel(String label) {
    return OrderStatus.values.firstWhere(
      (s) => s.label.toLowerCase() == label.toLowerCase(),
      orElse: () => OrderStatus.processing,
    );
  }

  int get step {
    switch (this) {
      case OrderStatus.processing:
        return 0;
      case OrderStatus.shipped:
        return 1;
      case OrderStatus.delivered:
        return 2;
      case OrderStatus.cancelled:
      case OrderStatus.returned:
        return -1;
    }
  }

  bool get isCancelled => this == OrderStatus.cancelled;
}
