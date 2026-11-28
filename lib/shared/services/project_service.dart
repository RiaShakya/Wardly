
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/project_model.dart';

class ProjectService {
  final FirebaseFirestore db = FirebaseFirestore.instance;

  Future<String> createProject({
    required String title,
    required String description,
    required String location,
    required String status,
    required double progress,
    DateTime? startDate,
    DateTime? endDate,
    String? imageUrl,
  }) async {
    final ref = db.collection('projects').doc();

    final project = ProjectModel(
      id: ref.id,
      title: title,
      description: description,
      location: location,
      status: status,
      progress: progress,
      startDate: startDate,
      endDate: endDate,
      imageUrl: imageUrl,
    );

    await ref.set(project.toMap());

    return ref.id;
  }

  Stream<List<ProjectModel>> getProjects() {
    return db.collection('projects').snapshots().map(
          (snapshot) {
        return snapshot.docs
            .map((doc) => ProjectModel.fromDoc(doc))
            .toList();
      },
    );
  }

  Future<void> updateProject(
      String projectId,
      Map<String, dynamic> data,
      ) async {
    if (data.containsKey('progress')) {
      final progress = (data['progress'] as num).toDouble();

      if (progress < 0 || progress > 100) {
        throw ArgumentError('Progress must be between 0 and 100.');
      }
    }

    await db.collection('projects').doc(projectId).update(data);
  }

  Future<void> deleteProject(String projectId) async {
    await db.collection('projects').doc(projectId).delete();
  }
}
