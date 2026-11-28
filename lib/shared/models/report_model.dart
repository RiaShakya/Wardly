
import 'package:cloud_firestore/cloud_firestore.dart';

class ReportModel {
  final String id;
  final String citizenId;
  final String title;
  final String category;
  final String description;
  final String location;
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
      status: data['status'] ?? 'Pending',
      imageUrl: data['imageUrl'],
      createdAt:
      (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
