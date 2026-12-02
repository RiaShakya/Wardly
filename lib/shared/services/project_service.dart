
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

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
    String? municipality,
    String? wardNumber,
  }) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Please sign in first.');
    }

    // Get the officer's ward details if they were not supplied.
    final officerDoc =
    await db.collection('officers').doc(user.uid).get();

    final officerData = officerDoc.data();

    final projectMunicipality =
        municipality ?? officerData?['municipality']?.toString();

    final projectWard =
        wardNumber ?? officerData?['wardNumber']?.toString();

    if (projectMunicipality == null ||
        projectMunicipality.isEmpty ||
        projectWard == null ||
        projectWard.isEmpty) {
      throw Exception(
        'Officer municipality or ward number is missing.',
      );
    }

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
      municipality: projectMunicipality,
      wardNumber: projectWard,
    );

    await ref.set({
      ...project.toMap(),
      'createdBy': user.uid,
    });

    return ref.id;
  }

  // Existing method for the officer side.
  Stream<List<ProjectModel>> getProjects() {
    return db.collection('projects').snapshots().map(
          (snapshot) {
        return snapshot.docs
            .map((doc) => ProjectModel.fromDoc(doc))
            .toList();
      },
    );
  }

  // New method for the citizen side.
  // Citizens receive only projects from their own municipality and ward.
  Stream<List<ProjectModel>> getCitizenProjects(String userId) async* {
    final userDoc =
    await db.collection('users').doc(userId).get();

    if (!userDoc.exists) {
      yield [];
      return;
    }

    final userData = userDoc.data();

    final municipality =
    userData?['municipality']?.toString();

    final wardNumber =
    userData?['wardNumber']?.toString();

    if (municipality == null ||
        municipality.isEmpty ||
        wardNumber == null ||
        wardNumber.isEmpty) {
      yield [];
      return;
    }

    yield* db
        .collection('projects')
        .where('municipality', isEqualTo: municipality)
        .where('wardNumber', isEqualTo: wardNumber)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
          .map((doc) => ProjectModel.fromDoc(doc))
          .toList(),
    );
  }

  Future<void> updateProject(
      String projectId,
      Map<String, dynamic> data,
      ) async {
    if (data.containsKey('progress')) {
      final progress = (data['progress'] as num).toDouble();

      if (progress < 0 || progress > 100) {
        throw ArgumentError(
          'Progress must be between 0 and 100.',
        );
      }
    }

    await db.collection('projects').doc(projectId).update(data);
  }

  Future<void> deleteProject(String projectId) async {
    await db.collection('projects').doc(projectId).delete();
  }
}
