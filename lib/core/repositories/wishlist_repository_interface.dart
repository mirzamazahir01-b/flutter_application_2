import '../../models/saved_product.dart';

abstract class IWishlistRepository {
  Stream<List<SavedProductModel>> getWishlist(String userId);
  Future<void> toggleWishlist(String userId, SavedProductModel product);
  Future<bool> isSaved(String userId, String productId);
}
