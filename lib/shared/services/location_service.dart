
import 'package:cloud_firestore/cloud_firestore.dart';

class MunicipalityOption {
  final String id;
  final String name;
  final List<String> wards;

  MunicipalityOption({
    required this.id,
    required this.name,
    required this.wards,
  });

  factory MunicipalityOption.fromDocument(
      QueryDocumentSnapshot<Map<String, dynamic>> document,
      ) {
    final data = document.data();

    final wards = (data['wards'] as List<dynamic>? ?? [])
        .map((ward) => ward.toString())
        .toList();

    wards.sort((a, b) {
      final numberA = int.tryParse(a);
      final numberB = int.tryParse(b);

      if (numberA != null && numberB != null) {
        return numberA.compareTo(numberB);
      }

      return a.compareTo(b);
    });

    return MunicipalityOption(
      id: document.id,
      name: data['name']?.toString() ?? '',
      wards: wards,
    );
  }
}

class LocationService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<MunicipalityOption>> getMunicipalities() {
    return _db
        .collection('municipalities')
        .orderBy('name')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((document) =>
          MunicipalityOption.fromDocument(document))
          .where((municipality) => municipality.name.isNotEmpty)
          .toList();
    });
  }
}
