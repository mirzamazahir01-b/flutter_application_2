class Product {
  final String id;
  final String brand; // New field for premium brand details
  final String category;
  final String subCategory;
  final String name;
  final double price; // Changed to double
  final List<String> images; // Array
  final String description;
  final List<String> size; // Array
  final List<String> colors; // Array
  final int stock;
  final int createdAt;
  final int views;
  final bool isTrending;

  const Product({
    required this.id,
    this.brand = 'LULU Fashion',
    required this.category,
    this.subCategory = '',
    required this.name,
    required this.price,
    required this.images,
    this.description = '',
    this.size = const [],
    this.colors = const [],
    this.stock = 0,
    required this.createdAt,
    this.views = 0,
    this.isTrending = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'brand': brand,
      'category': category,
      'subCategory': subCategory,
      'name': name,
      'price': price,
      'images': images,
      'description': description,
      'size': size,
      'colors': colors,
      'stock': stock,
      'createdAt': createdAt,
      'views': views,
      'isTrending': isTrending,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map, String docId) {
    return Product(
      id: docId,
      brand: map['brand'] ?? 'LULU Fashion',
      category: map['category'] ?? '',
      subCategory: map['subCategory'] ?? '',
      name: map['name'] ?? '',
      price: (map['price'] ?? 0.0).toDouble(),
      images: List<String>.from(map['images'] ?? []),
      description: map['description'] ?? '',
      size: List<String>.from(map['size'] ?? []),
      colors: List<String>.from(map['colors'] ?? []),
      stock: map['stock'] ?? 0,
      createdAt: map['createdAt'] ?? DateTime.now().millisecondsSinceEpoch,
      views: map['views'] ?? 0,
      isTrending: map['isTrending'] ?? false,
    );
  }

  Product copyWith({
    String? id,
    String? brand,
    String? category,
    String? subCategory,
    String? name,
    double? price,
    List<String>? images,
    String? description,
    List<String>? size,
    List<String>? colors,
    int? stock,
    int? createdAt,
    int? views,
    bool? isTrending,
  }) {
    return Product(
      id: id ?? this.id,
      brand: brand ?? this.brand,
      category: category ?? this.category,
      subCategory: subCategory ?? this.subCategory,
      name: name ?? this.name,
      price: price ?? this.price,
      images: images ?? this.images,
      description: description ?? this.description,
      size: size ?? this.size,
      colors: colors ?? this.colors,
      stock: stock ?? this.stock,
      createdAt: createdAt ?? this.createdAt,
      views: views ?? this.views,
      isTrending: isTrending ?? this.isTrending,
    );
  }
}
