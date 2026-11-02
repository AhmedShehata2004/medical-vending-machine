import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String uid;
  final String email;
  final String firstName;
  final String lastName;
  final String phone;
  final int age;
  final String role; // 'user' or 'admin'
  final bool isActive;
  final String address;
  final String photoUrl;
  final String cardNumber;
  final String cardHolder;
  final String cardExpiry;

  const UserEntity({
    required this.uid,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.age,
    required this.role,
    this.isActive = true,
    this.address = ' كفر الشيخ - مصر',
    this.photoUrl = '',
    this.cardNumber = '**** **** **** 2026',
    this.cardHolder = '',
    this.cardExpiry = '12/28',
  });

  bool get isAdmin => role == 'admin';

  String get fullName => '$firstName $lastName'.trim();

  UserEntity copyWith({
    String? uid,
    String? email,
    String? firstName,
    String? lastName,
    String? phone,
    int? age,
    String? role,
    bool? isActive,
    String? address,
    String? photoUrl,
    String? cardNumber,
    String? cardHolder,
    String? cardExpiry,
  }) {
    return UserEntity(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phone: phone ?? this.phone,
      age: age ?? this.age,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      address: address ?? this.address,
      photoUrl: photoUrl ?? this.photoUrl,
      cardNumber: cardNumber ?? this.cardNumber,
      cardHolder: cardHolder ?? this.cardHolder,
      cardExpiry: cardExpiry ?? this.cardExpiry,
    );
  }

  @override
  List<Object?> get props => [
        uid,
        email,
        firstName,
        lastName,
        phone,
        age,
        role,
        isActive,
        address,
        photoUrl,
        cardNumber,
        cardHolder,
        cardExpiry,
      ];
}
