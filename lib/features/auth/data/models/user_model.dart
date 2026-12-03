import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.uid,
    required super.email,
    required super.firstName,
    required super.lastName,
    required super.phone,
    required super.age,
    required super.role,
    super.isActive = true,
    super.address = 'القاهرة، مصر',
    super.photoUrl = '',
    super.cardNumber = '**** **** **** 2026',
    super.cardHolder = '',
    super.cardExpiry = '12/28', 
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String uid) {
    return UserModel(
      uid: uid,
      email: map['email'] as String? ?? '',
      firstName: map['firstName'] as String? ?? '',
      lastName: map['lastName'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      age: (map['age'] as num?)?.toInt() ?? 18,
      role: map['role'] as String? ?? 'user',
      isActive: map['isActive'] as bool? ?? true,
      address: map['address'] as String? ?? 'القاهرة، مصر',
      photoUrl: map['photoUrl'] as String? ?? '',
      cardNumber: map['cardNumber'] as String? ?? '**** **** **** 2026',
      cardHolder: map['cardHolder'] as String? ?? (map['firstName'] != null ? '${map['firstName']} ${map['lastName'] ?? ''}'.trim() : ''),
      cardExpiry: map['cardExpiry'] as String? ?? '12/28',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'phone': phone,
      'age': age,
      'role': role,
      'isActive': isActive,
      'address': address,
      'photoUrl': photoUrl,
      'cardNumber': cardNumber,
      'cardHolder': cardHolder,
      'cardExpiry': cardExpiry,
      'updatedAt': DateTime.now().toIso8601String(),
    };
  }

  Map<String, dynamic> toInitialMap() {
    return {
      ...toMap(),
      'createdAt': DateTime.now().toIso8601String(),
    };
  }
}
