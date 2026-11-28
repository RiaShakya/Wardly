
import 'package:cloud_firestore/cloud_firestore.dart';

class ProjectModel {
  final String id;
  final String title;
  final String description;
  final String location;
  final String status;
  final double progress;
  final DateTime? startDate;
  final DateTime? endDate;
  final String? imageUrl;

  ProjectModel({
    required this.id,
    required this.title,
    required this.description,
    required this.location,
    required this.status,
    required this.progress,
    this.startDate,
    this.endDate,
    this.imageUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'location': location,
      'status': status,
      'progress': progress,
      'startDate': startDate == null
          ? null
          : Timestamp.fromDate(startDate!),
      'endDate': endDate == null
          ? null
          : Timestamp.fromDate(endDate!),
      'imageUrl': imageUrl,
    };
  }

  factory ProjectModel.fromDoc(
      DocumentSnapshot<Map<String, dynamic>> doc,
      ) {
    final data = doc.data() ?? {};

    return ProjectModel(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      location: data['location'] ?? '',
      status: data['status'] ?? 'Planned',
      progress: (data['progress'] as num?)?.toDouble() ?? 0,
      startDate:
      (data['startDate'] as Timestamp?)?.toDate(),
      endDate:
      (data['endDate'] as Timestamp?)?.toDate(),
      imageUrl: data['imageUrl'],
    );
  }
}
