import '../../models/product.dart';

abstract class IProductRepository {
  Stream<List<Product>> getProducts();
  Stream<List<Product>> getProductsByCategory(String category);
  Future<Product?> getProductById(String id);
}
