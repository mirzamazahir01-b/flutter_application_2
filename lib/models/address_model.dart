class AddressModel {
  final String addressId;
  final String userId;
  final String type;
  final String name;
  final String phone;
  final String addressLine;
  final String city;
  final bool isDefault;

  AddressModel({
    required this.addressId,
    required this.userId,
    required this.type,
    required this.name,
    required this.phone,
    required this.addressLine,
    required this.city,
    required this.isDefault,
  });

  Map<String, dynamic> toMap() {
    return {
      'addressId': addressId,
      'userId': userId,
      'type': type,
      'name': name,
      'phone': phone,
      'addressLine': addressLine,
      'city': city,
      'isDefault': isDefault,
    };
  }

  factory AddressModel.fromMap(Map<String, dynamic> map, String docId) {
    return AddressModel(
      addressId: docId,
      userId: map['userId'] ?? '',
      type: map['type'] ?? 'Home',
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      addressLine: map['addressLine'] ?? '',
      city: map['city'] ?? '',
      isDefault: map['isDefault'] ?? false,
    );
  }
}
