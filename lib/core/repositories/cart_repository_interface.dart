import '../../models/cart_item.dart';

abstract class ICartRepository {
  Stream<List<CartItemModel>> getCart(String userId);
  Future<void> addToCart(String userId, CartItemModel item);
  Future<void> removeFromCart(String userId, String itemId);
  Future<void> updateCartQuantity(String userId, String itemId, int quantity);
  Future<void> clearCart(String userId);
}
