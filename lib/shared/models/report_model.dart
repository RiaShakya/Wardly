
import 'package:cloud_firestore/cloud_firestore.dart';

class ReportModel {
  final String id;
  final String citizenId;
  final String title;
  final String category;
  final String description;
  final String location;

  // Incident location
  final String municipalityId;
  final String municipality;
  final String wardNumber;

  final String status;
  final String? imageUrl;
  final DateTime? createdAt;

  ReportModel({
    required this.id,
    required this.citizenId,
    required this.title,
    required this.category,
    required this.description,
    required this.location,
    this.municipalityId = '',
    this.municipality = '',
    this.wardNumber = '',
    required this.status,
    this.imageUrl,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'citizenId': citizenId,
      'title': title,
      'category': category,
      'description': description,
      'location': location,

      // Save the incident's actual municipality and ward.
      'municipalityId': municipalityId,
      'municipality': municipality,
      'wardNumber': wardNumber,

      'status': status,
      'imageUrl': imageUrl,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory ReportModel.fromDoc(
      DocumentSnapshot<Map<String, dynamic>> doc,
      ) {
    final data = doc.data() ?? {};

    return ReportModel(
      id: doc.id,
      citizenId: data['citizenId'] ?? '',
      title: data['title'] ?? '',
      category: data['category'] ?? '',
      description: data['description'] ?? '',
      location: data['location'] ?? '',

      municipalityId: data['municipalityId'] ?? '',
      municipality: data['municipality'] ?? '',
      wardNumber: data['wardNumber'] ?? '',

      status: data['status'] ?? 'Pending',
      imageUrl: data['imageUrl'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
