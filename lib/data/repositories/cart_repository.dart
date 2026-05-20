import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/repositories/cart_repository_interface.dart';
import '../../models/cart_item.dart';

class CartRepository implements ICartRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Stream<List<CartItemModel>> getCart(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('cart')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => CartItemModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  @override
  Future<void> addToCart(String userId, CartItemModel item) async {
    final cartRef = _firestore
        .collection('users')
        .doc(userId)
        .collection('cart')
        .doc('${item.productId}_${item.selectedSize}');

    final doc = await cartRef.get();
    if (doc.exists) {
      await cartRef.update({
        'quantity': FieldValue.increment(item.quantity),
      });
    } else {
      await cartRef.set(item.toMap());
    }
  }

  @override
  Future<void> removeFromCart(String userId, String itemId) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('cart')
        .doc(itemId)
        .delete();
  }

  @override
  Future<void> updateCartQuantity(String userId, String itemId, int quantity) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('cart')
        .doc(itemId)
        .update({'quantity': quantity});
  }

  @override
  Future<void> clearCart(String userId) async {
    final cartItems = await _firestore
        .collection('users')
        .doc(userId)
        .collection('cart')
        .get();
    
    final batch = _firestore.batch();
    for (var doc in cartItems.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}
