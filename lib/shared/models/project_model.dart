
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
  final String? municipality;
  final String? wardNumber;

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
    this.municipality,
    this.wardNumber,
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
      'municipality': municipality,
      'wardNumber': wardNumber,
    };
  }

  factory ProjectModel.fromDoc(
      DocumentSnapshot<Map<String, dynamic>> doc,
      ) {
    final data = doc.data() ?? {};

    DateTime? readDate(dynamic value) {
      if (value is Timestamp) {
        return value.toDate();
      }

      if (value is DateTime) {
        return value;
      }

      return null;
    }

    return ProjectModel(
      id: doc.id,
      title: (data['title'] ?? data['name'] ?? '').toString(),
      description: (data['description'] ?? '').toString(),
      location: (data['location'] ?? '').toString(),
      status: (data['status'] ?? 'Planned').toString(),
      progress: (data['progress'] as num?)?.toDouble() ?? 0,
      startDate: readDate(data['startDate']),
      endDate: readDate(data['endDate']),
      imageUrl: data['imageUrl']?.toString(),
      municipality: data['municipality']?.toString(),
      wardNumber: data['wardNumber']?.toString(),
    );
  }
}
