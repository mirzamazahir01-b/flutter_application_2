import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../data/dummy_data.dart';

class ProductDetailsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Returns a real-time stream of a product.
  /// Falls back to DummyData if Firestore doesn't have it yet
  /// (e.g. seeding still in progress or network error).
  Stream<Product?> getProductStream(String productId) {
    if (productId.isEmpty) {
      return Stream.value(null);
    }

    return _firestore
        .collection('products')
        .doc(productId)
        .snapshots()
        .map((snapshot) {
      if (snapshot.exists && snapshot.data() != null) {
        try {
          return Product.fromMap(snapshot.data()!, snapshot.id);
        } catch (e) {
          debugPrint('[ProductDetailsService] fromMap error for $productId: $e');
        }
      }

      // ── Fallback: look up in local DummyData ─────────────────────────────
      debugPrint(
        '[ProductDetailsService] "$productId" not in Firestore — falling back to DummyData',
      );
      try {
        return DummyData.products.firstWhere((p) => p.id == productId);
      } catch (_) {
        debugPrint('[ProductDetailsService] "$productId" not found in DummyData either');
        return null;
      }
    }).handleError((e) {
      debugPrint('[ProductDetailsService] Firestore stream error: $e');
      // On error also try local fallback
      try {
        return DummyData.products.firstWhere((p) => p.id == productId);
      } catch (_) {
        return null;
      }
    });
  }

  Future<void> incrementProductViews(String productId) async {
    try {
      final docRef = _firestore.collection('products').doc(productId);
      await docRef.update({'views': FieldValue.increment(1)});
    } catch (_) {
      // Silently ignore — view count is non-critical
    }
  }
}
