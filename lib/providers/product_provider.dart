import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/product_service.dart';
import '../data/data_seeder.dart';

class ProductProvider extends ChangeNotifier {
  final ProductService _productService = ProductService();
  String _selectedCategory = 'All';
  List<Product> _allProducts = [];
  bool _isLoading = false;

  String get selectedCategory => _selectedCategory;
  bool get isLoading => _isLoading;

  ProductProvider() {
    initialize();
  }

  Future<void> initialize() async {
    if (_isLoading) return;
    
    _isLoading = true;
    notifyListeners();

    try {
      // Senior developer approach: Proactive data verification via DataSeeder
      final isNeeded = await DataSeeder.needsSeeding();
      if (isNeeded) {
        debugPrint('Product catalog is missing or empty. Seeding from local assets...');
        await DataSeeder.syncProducts();
      }

      // Listen to the stream for real-time updates
      _productService.getAllProducts().listen(
        (products) {
          _allProducts = products;
          _isLoading = false;
          notifyListeners();
        },
        onError: (error) {
          debugPrint('Product Stream Error: $error');
          _isLoading = false;
          notifyListeners();
        },
      );
    } catch (e) {
      debugPrint('Initialization error: $e');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    _allProducts = [];
    await initialize();
  }

  void selectCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  Stream<List<Product>> get productStream =>
      _productService.getProductsByCategory(_selectedCategory);

  List<Product> get products {
    if (_selectedCategory == 'All') {
      return _allProducts;
    }
    return _allProducts
        .where((p) => p.category == _selectedCategory)
        .toList();
  }

  List<Product> get trendingProducts {
    return _allProducts.where((p) => p.isTrending).toList();
  }

  List<Product> getCategoryProducts(String category) {
    if (category == 'All') return _allProducts;
    return _allProducts.where((p) => p.category == category).toList();
  }
}
