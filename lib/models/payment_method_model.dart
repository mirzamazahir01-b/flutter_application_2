class PaymentMethodModel {
  final String paymentId;
  final String userId;
  final String type; // e.g., 'Visa', 'MasterCard', 'UPI'
  final String number; // e.g., '**** **** **** 4242' or UPI ID
  final String holder;
  final String expiry;
  final String logo; // e.g., 'VISA', 'MC', 'Google Pay'

  PaymentMethodModel({
    required this.paymentId,
    required this.userId,
    required this.type,
    required this.number,
    required this.holder,
    required this.expiry,
    required this.logo,
  });

  Map<String, dynamic> toMap() {
    return {
      'paymentId': paymentId,
      'userId': userId,
      'type': type,
      'number': number,
      'holder': holder,
      'expiry': expiry,
      'logo': logo,
    };
  }

  factory PaymentMethodModel.fromMap(Map<String, dynamic> map, String docId) {
    return PaymentMethodModel(
      paymentId: docId,
      userId: map['userId'] ?? '',
      type: map['type'] ?? '',
      number: map['number'] ?? '',
      holder: map['holder'] ?? '',
      expiry: map['expiry'] ?? '',
      logo: map['logo'] ?? '',
    );
  }
}
