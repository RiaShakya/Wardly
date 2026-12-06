
import 'package:wardly_app/shared/services/api_service.dart';

class MunicipalityOption {
  final String id;
  final String name;
  final List<String> wards;

  MunicipalityOption({
    required this.id,
    required this.name,
    required this.wards,
  });

  factory MunicipalityOption.fromMap(
      Map<String, dynamic> data,
      ) {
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
      id: data['id'].toString(),
      name: data['name']?.toString() ?? '',
      wards: wards,
    );
  }
}

class LocationService {
  Stream<List<MunicipalityOption>> getMunicipalities() {
    return Stream.fromFuture(
      ApiService.getMunicipalities(),
    ).map((data) {
      return data
          .map(
            (item) => MunicipalityOption.fromMap(
          Map<String, dynamic>.from(item),
        ),
      )
          .where((municipality) => municipality.name.isNotEmpty)
          .toList();
    });
  }
}
