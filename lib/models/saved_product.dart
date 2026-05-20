class SavedProductModel {
  final String id;
  final String name;
  final double price;
  final String image;
  final String description;

  SavedProductModel({
    required this.id,
    required this.name,
    required this.price,
    required this.image,
    this.description = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'image': image,
      'description': description,
    };
  }

  factory SavedProductModel.fromMap(Map<String, dynamic> map, String docId) {
    return SavedProductModel(
      id: docId,
      name: map['name'] ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      image: map['image'] ?? map['imagePath'] ?? '', // Fallback
      description: map['description'] ?? '',
    );
  }
}
