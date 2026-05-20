import 'cart_item.dart';

class OrderModel {
  final String orderId;
  final String userId;
  final List<CartItemModel> items;
  final double subtotal;
  final double shipping;
  final double totalAmount;
  final String address;
  final String phone;
  final String paymentMethod;
  final String status;
  final DateTime createdAt;
  final DateTime deliveryDate;

  OrderModel({
    required this.orderId,
    required this.userId,
    required this.items,
    required this.subtotal,
    this.shipping = 0.0,
    required this.totalAmount,
    required this.address,
    required this.phone,
    required this.paymentMethod,
    required this.status,
    required this.createdAt,
    DateTime? deliveryDate,
  }) : deliveryDate =
            deliveryDate ?? _defaultDelivery(createdAt);

  /// Fallback: +10 calendar days (used when reading old orders without the field)
  static DateTime _defaultDelivery(DateTime created) =>
      created.add(const Duration(days: 10));

  Map<String, dynamic> toMap() {
    return {
      'orderId': orderId,
      'userId': userId,
      'items': items.map((i) => i.toMap()).toList(),
      'subtotal': subtotal,
      'shipping': shipping,
      'totalAmount': totalAmount,
      'address': address,
      'phone': phone,
      'paymentMethod': paymentMethod,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'deliveryDate': deliveryDate.toIso8601String(),
    };
  }

  factory OrderModel.fromMap(Map<String, dynamic> map, String docId) {
    final createdAt =
        DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now();
    final deliveryDate = map['deliveryDate'] != null
        ? DateTime.tryParse(map['deliveryDate']) ?? _defaultDelivery(createdAt)
        : _defaultDelivery(createdAt);

    return OrderModel(
      orderId: docId,
      userId: map['userId'] ?? '',
      items: (map['items'] as List? ?? [])
          .map((i) => CartItemModel.fromMap(i as Map<String, dynamic>, ''))
          .toList(),
      subtotal: (map['subtotal'] as num?)?.toDouble() ??
          (map['totalAmount'] as num?)?.toDouble() ??
          0.0,
      shipping: (map['shipping'] as num?)?.toDouble() ?? 0.0,
      totalAmount: (map['totalAmount'] as num?)?.toDouble() ?? 0.0,
      address: map['address'] ?? '',
      phone: map['phone'] ?? '',
      paymentMethod: map['paymentMethod'] ?? 'N/A',
      status: map['status'] ?? 'Processing',
      createdAt: createdAt,
      deliveryDate: deliveryDate,
    );
  }
}
