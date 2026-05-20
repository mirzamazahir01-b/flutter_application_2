import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';

class ProductService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<Product>> getAllProducts() {
    return _firestore
        .collection('products')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Product.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  Stream<List<Product>> getProductsByCategory(String category) {
    if (category == 'All') return getAllProducts();

    return _firestore
        .collection('products')
        .where('category', isEqualTo: category)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Product.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  Stream<List<Product>> getProductsBySubCategory(String category, String subCategory) {
    return _firestore
        .collection('products')
        .where('category', isEqualTo: category)
        .where('subCategory', isEqualTo: subCategory)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Product.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  Stream<List<Product>> getTrendingProducts() {
    return _firestore
        .collection('products')
        .where('isTrending', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Product.fromMap(doc.data(), doc.id))
          .toList();
    });
  }
  Future<int> getProductCount() async {
    final snapshot = await _firestore.collection('products').limit(1).get();
    return snapshot.size;
  }

  Future<void> seedProducts(List<Product> products) async {
    final batch = _firestore.batch();
    for (final product in products) {
      final docRef = _firestore.collection('products').doc(product.id);
      batch.set(docRef, product.toMap());
    }
    await batch.commit();
  }
}
