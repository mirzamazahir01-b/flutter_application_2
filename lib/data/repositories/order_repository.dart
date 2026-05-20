import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/repositories/order_repository_interface.dart';
import '../../models/order_model.dart';

class OrderRepository implements IOrderRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<void> placeOrder(OrderModel order) async {
    await _firestore.collection('orders').doc(order.orderId).set(order.toMap());
  }

  @override
  Stream<List<OrderModel>> getOrders(String userId) {
    return _firestore
        .collection('orders')
        .where('userId', isEqualTo: userId)
        // Removed .orderBy() to prevent [cloud_firestore/failed-precondition] error
        // as it requires a composite index that might not be created yet.
        .snapshots()
        .map((snapshot) {
      final orders = snapshot.docs
          .map((doc) => OrderModel.fromMap(doc.data(), doc.id))
          .toList();
      
      // Sort locally by createdAt descending to maintain the expected order
      orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      
      return orders;
    });
  }
}
