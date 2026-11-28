
import 'package:cloud_firestore/cloud_firestore.dart';

class NoticeModel {
  final String id;
  final String title;
  final String description;
  final String category;
  final String location;
  final bool isEmergency;
  final String createdBy;
  final DateTime? createdAt;

  NoticeModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.location,
    this.isEmergency = false,
    required this.createdBy,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'category': category,
      'location': location,
      'isEmergency': isEmergency,
      'createdBy': createdBy,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory NoticeModel.fromDoc(
      DocumentSnapshot<Map<String, dynamic>> doc,
      ) {
    final data = doc.data() ?? {};

    return NoticeModel(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      category: data['category'] ?? 'General',
      location: data['location'] ?? '',
      isEmergency: data['isEmergency'] ?? false,
      createdBy: data['createdBy'] ?? '',
      createdAt:
      (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
