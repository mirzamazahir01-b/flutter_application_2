import '../../models/order_model.dart';

abstract class IOrderRepository {
  Future<void> placeOrder(OrderModel order);
  Stream<List<OrderModel>> getOrders(String userId);
}
