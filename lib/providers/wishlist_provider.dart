import 'dart:async';
import 'package:flutter/material.dart';
import '../models/saved_product.dart';
import '../services/wishlist_service.dart';

class WishlistProvider extends ChangeNotifier {
  final WishlistService _wishlistService = WishlistService();
  List<SavedProductModel> _savedItems = [];
  String? _userId;
  StreamSubscription<List<SavedProductModel>>? _subscription;

  List<SavedProductModel> get savedItems => List.unmodifiable(_savedItems);
  int get totalSavedItems => _savedItems.length;

  void init(String userId) {
    if (userId.isEmpty) {
      if (_userId == null && _subscription == null && _savedItems.isEmpty) return;
      _reset();
      return;
    }
    // Always re-init if userId changes
    if (_userId == userId && _subscription != null) return;
    _userId = userId;

    debugPrint('[WishlistProvider] Initializing for user: $userId');

    _subscription?.cancel();
    _subscription = _wishlistService.getWishlist(userId).listen(
      (items) {
        debugPrint('[WishlistProvider] Stream update: ${items.length} items');
        _savedItems = items;
        notifyListeners();
      },
      onError: (e) {
        debugPrint('[WishlistProvider] Stream error: $e');
      },
    );
  }

  void _reset() {
    _userId = null;
    _subscription?.cancel();
    _subscription = null;
    _savedItems = [];
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  bool isProductSaved(String productId) {
    return _savedItems.any((item) => item.id == productId);
  }

  Future<void> toggleFavorite(SavedProductModel product) async {
    if (_userId == null || _userId!.isEmpty) {
      debugPrint('[WishlistProvider] toggleFavorite called but _userId is null/empty!');
      return;
    }

    final alreadySaved = isProductSaved(product.id);
    debugPrint('[WishlistProvider] toggleFavorite: ${product.id}, currently saved=$alreadySaved');

    // Optimistic update — update UI immediately before Firestore responds
    if (alreadySaved) {
      _savedItems = _savedItems.where((item) => item.id != product.id).toList();
    } else {
      _savedItems = [..._savedItems, product];
    }
    notifyListeners();

    // Sync to Firestore in background
    try {
      if (alreadySaved) {
        await _wishlistService.removeFromWishlist(_userId!, product.id);
        debugPrint('[WishlistProvider] Removed ${product.id} from Firestore wishlist');
      } else {
        await _wishlistService.addToWishlist(_userId!, product);
        debugPrint('[WishlistProvider] Added ${product.id} to Firestore wishlist');
      }
    } catch (e) {
      debugPrint('[WishlistProvider] Firestore sync error: $e — reverting optimistic update');
      // Revert if Firestore fails
      if (alreadySaved) {
        _savedItems = [..._savedItems, product];
      } else {
        _savedItems = _savedItems.where((item) => item.id != product.id).toList();
      }
      notifyListeners();
    }
  }

  Future<void> removeSavedProduct(String productId) async {
    if (_userId == null || _userId!.isEmpty) return;

    // Optimistic update
    final removed = _savedItems.firstWhere(
      (item) => item.id == productId,
      orElse: () => SavedProductModel(id: '', name: '', price: 0, image: ''),
    );
    _savedItems = _savedItems.where((item) => item.id != productId).toList();
    notifyListeners();

    try {
      await _wishlistService.removeFromWishlist(_userId!, productId);
    } catch (e) {
      debugPrint('[WishlistProvider] Remove error: $e');
      // Revert
      if (removed.id.isNotEmpty) {
        _savedItems = [..._savedItems, removed];
        notifyListeners();
      }
    }
  }
}
