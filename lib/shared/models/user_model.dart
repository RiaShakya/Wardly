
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

  // Display-friendly ward information.
  String get ward {
    if (municipality.isEmpty || wardNumber.isEmpty) {
      return 'Not provided';
    }

    return 'Ward No. $wardNumber, $municipality';
  }

  // Convert SQL Server API response into UserModel.
  factory UserModel.fromMap(
      String uid,
      Map<String, dynamic> map,
      ) {
    final createdAtValue = map['CreatedAt'] ?? map['createdAt'];

    DateTime? parsedCreatedAt;

    if (createdAtValue is DateTime) {
      parsedCreatedAt = createdAtValue;
    } else if (createdAtValue is String) {
      parsedCreatedAt = DateTime.tryParse(createdAtValue);
    }

    return UserModel(
      uid: (map['FirebaseUID'] ?? map['uid'] ?? uid).toString(),
      name: (map['FullName'] ?? map['fullName'] ?? map['name'] ?? '')
          .toString(),
      email: (map['Email'] ?? map['email'] ?? '').toString(),
      phone: (map['Phone'] ?? map['phone'] ?? '').toString(),
      role: (map['Role'] ?? map['role'] ?? 'citizen')
          .toString()
          .toLowerCase(),
      municipality:
      (map['Municipality'] ?? map['municipality'] ?? '').toString(),
      wardNumber:
      (map['WardNumber'] ?? map['wardNumber'] ?? '').toString(),
      createdAt: parsedCreatedAt,
    );
  }
}
