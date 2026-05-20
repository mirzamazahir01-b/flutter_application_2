class ReviewModel {
  final String reviewId;
  final String userId;
  final String productId;
  final String product; // product name for display
  final String productImage; // product image for display
  final int rating;
  final String comment;
  final String avatar;
  final String name;
  final int helpfulCount;
  final DateTime createdAt;

  ReviewModel({
    required this.reviewId,
    required this.userId,
    required this.productId,
    required this.product,
    required this.productImage,
    required this.rating,
    required this.comment,
    required this.avatar,
    required this.name,
    this.helpfulCount = 0,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'reviewId': reviewId,
      'userId': userId,
      'productId': productId,
      'product': product,
      'productImage': productImage,
      'rating': rating,
      'comment': comment,
      'avatar': avatar,
      'name': name,
      'helpfulCount': helpfulCount,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ReviewModel.fromMap(Map<String, dynamic> map, String docId) {
    return ReviewModel(
      reviewId: docId,
      userId: map['userId'] ?? '',
      productId: map['productId'] ?? '',
      product: map['product'] ?? '',
      productImage: map['productImage'] ?? '',
      rating: map['rating'] ?? 5,
      comment: map['comment'] ?? '',
      avatar: map['avatar'] ?? 'U',
      name: map['name'] ?? '',
      helpfulCount: map['helpfulCount'] ?? 0,
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
    );
  }
}
