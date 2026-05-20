import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/saved_product.dart';

class WishlistService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<SavedProductModel>> getWishlist(String userId) {
    if (userId.isEmpty) return Stream.value([]);
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('wishlist')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => SavedProductModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  Future<void> addToWishlist(String userId, SavedProductModel product) async {
    final wishlistRef = _firestore
        .collection('users')
        .doc(userId)
        .collection('wishlist')
        .doc(product.id);

    // Prevent duplicates by just setting, which overwrites identically
    await wishlistRef.set(product.toMap());
  }

  Future<void> removeFromWishlist(String userId, String productId) async {
    final wishlistRef = _firestore
        .collection('users')
        .doc(userId)
        .collection('wishlist')
        .doc(productId);
    
    await wishlistRef.delete();
  }

  Future<void> toggleWishlist(String userId, SavedProductModel product) async {
    final wishlistRef = _firestore
        .collection('users')
        .doc(userId)
        .collection('wishlist')
        .doc(product.id);

    final doc = await wishlistRef.get();
    if (doc.exists) {
      await wishlistRef.delete();
    } else {
      await wishlistRef.set(product.toMap());
    }
  }

  Future<bool> isSaved(String userId, String productId) async {
    final doc = await _firestore
        .collection('users')
        .doc(userId)
        .collection('wishlist')
        .doc(productId)
        .get();
    return doc.exists;
  }
}
