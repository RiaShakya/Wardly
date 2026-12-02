
import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final String role;
  final String municipality;
  final String wardNumber;
  final DateTime? createdAt;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    this.role = 'citizen',
    this.municipality = '',
    this.wardNumber = '',
    this.createdAt,
  });

  // Display-friendly ward information for the ProfileScreen.
  String get ward {
    if (municipality.isEmpty || wardNumber.isEmpty) {
      return 'Not provided';
    }

    return 'Ward No. $wardNumber, $municipality';
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
      'municipality': municipality,
      'wardNumber': wardNumber,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory UserModel.fromMap(
      String uid,
      Map<String, dynamic> map,
      ) {
    return UserModel(
      uid: uid,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      role: map['role'] ?? 'citizen',
      municipality: map['municipality'] ?? '',
      wardNumber: map['wardNumber']?.toString() ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
