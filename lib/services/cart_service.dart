import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cart_item.dart';

class CartService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _itemsRef(String userId) {
    if (userId.isEmpty) {
      // In a real senior app, we might throw a custom exception or use an empty ref,
      // but here we ensure the logic calling it handles the empty state first.
      // We'll return the collection without the .doc() call if empty to avoid the crash,
      // though providers should gate this.
      return _firestore.collection('carts').doc('EMPTY').collection('items');
    }
    return _firestore
        .collection('carts')
        .doc(userId)
        .collection('items');
  }

  /// Public accessor used by CheckoutService for batched cart clearing.
  CollectionReference<Map<String, dynamic>> getCartRef(String userId) =>
      _itemsRef(userId);

  /// Real-time stream of cart items — optimized: single collection listener
  Stream<List<CartItemModel>> getCartStream(String userId) {
    if (userId.isEmpty) return Stream.value([]);
    return _itemsRef(userId).snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => CartItemModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  /// Add item — increments quantity if the same product+size already exists
  Future<void> addToCart(String userId, CartItemModel item) async {
    final docId = '${item.productId}_${item.selectedSize}';
    final ref = _itemsRef(userId).doc(docId);

    final doc = await ref.get();
    if (doc.exists) {
      await ref.update({'quantity': FieldValue.increment(item.quantity)});
    } else {
      await ref.set(item.toMap());
    }
  }

  /// Update quantity — removes item if quantity drops to 0
  Future<void> updateQuantity(
      String userId, String itemDocId, int newQuantity) async {
    final ref = _itemsRef(userId).doc(itemDocId);
    if (newQuantity <= 0) {
      await ref.delete();
    } else {
      await ref.update({'quantity': newQuantity});
    }
  }

  /// Remove single item by its document ID
  Future<void> removeItem(String userId, String itemDocId) async {
    await _itemsRef(userId).doc(itemDocId).delete();
  }

  /// Clear all items using a batched write — avoids multiple round trips
  Future<void> clearCart(String userId) async {
    final snapshot = await _itemsRef(userId).get();
    if (snapshot.docs.isEmpty) return;

    final batch = _firestore.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}
