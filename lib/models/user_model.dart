class UserModel {
  final String uid;
  final String name;
  final String email;
  final String? profileImageUrl;
  final String membership;
  final String language;
  final String currency;
  final int createdAt;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.profileImageUrl,
    this.membership = 'Gold',
    this.language = 'English',
    this.currency = 'LKR',
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'profileImageUrl': profileImageUrl,
      'membership': membership,
      'language': language,
      'currency': currency,
      'createdAt': createdAt,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      profileImageUrl: map['profileImageUrl'],
      membership: map['membership'] ?? 'Gold',
      language: map['language'] ?? 'English',
      currency: map['currency'] ?? 'LKR',
      createdAt: map['createdAt'] ?? DateTime.now().millisecondsSinceEpoch,
    );
  }
}
