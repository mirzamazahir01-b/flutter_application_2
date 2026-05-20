import 'package:cloud_firestore/cloud_firestore.dart';
import '../data/dummy_data.dart';
import 'package:flutter/foundation.dart';

class DataSeeder {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static Future<void> syncProducts() async {
    try {
      debugPrint('Starting Firestore Product Sync...');
      
      // Senior approach: Clean up existing data to ensure consistency
      final existingDocs = await _firestore.collection('products').get();
      if (existingDocs.docs.isNotEmpty) {
        debugPrint('Cleaning up ${existingDocs.docs.length} existing products...');
        final deleteBatch = _firestore.batch();
        for (var doc in existingDocs.docs) {
          deleteBatch.delete(doc.reference);
        }
        await deleteBatch.commit();
      }

      final batch = _firestore.batch();
      int count = 0;
      for (var product in DummyData.products) {
        final docRef = _firestore.collection('products').doc(product.id);
        batch.set(docRef, product.toMap());
        count++;
      }
      
      await batch.commit();
      debugPrint('Firestore Product Sync Completed. Synchronized $count products.');
    } catch (e) {
      debugPrint('Error seeding data: $e');
      rethrow;
    }
  }

  /// Always re-seeds to pick up latest prices and product data
  static Future<bool> needsSeeding() async {
    return true;
  }
}
