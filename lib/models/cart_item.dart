class CartItemModel {
  final String id;        // Firestore document ID  (productId_selectedSize)
  final String productId;
  final String name;
  final String selectedSize;
  final String selectedColor;
  final double price;
  final String image;
  int quantity;

  CartItemModel({
    required this.id,
    required this.productId,
    required this.name,
    required this.selectedSize,
    this.selectedColor = '',
    required this.price,
    required this.image,
    this.quantity = 1,
  });

  /// Firestore document ID key: productId + selectedSize to prevent duplicates
  String get docId => '${productId}_$selectedSize';

  double get itemTotal => price * quantity;

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'name': name,
      'selectedSize': selectedSize,
      'selectedColor': selectedColor,
      'price': price,
      'image': image,
      'quantity': quantity,
    };
  }

  factory CartItemModel.fromMap(Map<String, dynamic> map, String docId) {
    return CartItemModel(
      id: docId,
      productId: map['productId'] ?? docId,
      name: map['name'] ?? '',
      selectedSize: map['selectedSize'] ?? map['size'] ?? '',
      selectedColor: map['selectedColor'] ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      image: map['image'] ?? map['imagePath'] ?? '',
      quantity: (map['quantity'] as num?)?.toInt() ?? 1,
    );
  }

  CartItemModel copyWith({int? quantity}) {
    return CartItemModel(
      id: id,
      productId: productId,
      name: name,
      selectedSize: selectedSize,
      selectedColor: selectedColor,
      price: price,
      image: image,
      quantity: quantity ?? this.quantity,
    );
  }
}
