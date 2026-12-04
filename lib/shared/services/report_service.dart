
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/report_model.dart';
import '../constants.dart';

class ReportService {
  final FirebaseFirestore db = FirebaseFirestore.instance;

  Future<String> createReport({
    required String citizenId,
    required String title,
    required String category,
    required String description,
    required String location,

    // Incident location
    required String municipalityId,
    required String municipality,
    required String wardNumber,

    String? imageUrl,
  }) async {
    final ref = db.collection('reports').doc();

    final report = ReportModel(
      id: ref.id,
      citizenId: citizenId,
      title: title,
      category: category,
      description: description,
      location: location,
      municipalityId: municipalityId,
      municipality: municipality,
      wardNumber: wardNumber,
      status: 'Pending',
      imageUrl: imageUrl,
    );

    await ref.set(report.toMap());

    return ref.id;
  }

  Stream<List<ReportModel>> myReports(String citizenId) {
    return db
        .collection('reports')
        .where('citizenId', isEqualTo: citizenId)
        .snapshots()
        .map((snapshot) {
      final reports = snapshot.docs
          .map((doc) => ReportModel.fromDoc(doc))
          .toList();

      reports.sort(
            (a, b) => (b.createdAt ?? DateTime(2000))
            .compareTo(a.createdAt ?? DateTime(2000)),
      );

      return reports;
    });
  }

  // Existing general stream retained for compatibility.
  // Officer access must be restricted by Firestore security rules.
  Stream<List<ReportModel>> allReports() {
    return db.collection('reports').snapshots().map((snapshot) {
      final reports = snapshot.docs
          .map((doc) => ReportModel.fromDoc(doc))
          .toList();

      reports.sort(
            (a, b) => (b.createdAt ?? DateTime(2000))
            .compareTo(a.createdAt ?? DateTime(2000)),
      );

      return reports;
    });
  }

  // Retrieve complaints assigned to a specific municipality and ward.
  Stream<List<ReportModel>> reportsForWard({
    required String municipalityId,
    required String wardNumber,
  }) {
    return db
        .collection('reports')
        .where('municipalityId', isEqualTo: municipalityId)
        .where('wardNumber', isEqualTo: wardNumber)
        .snapshots()
        .map((snapshot) {
      final reports = snapshot.docs
          .map((doc) => ReportModel.fromDoc(doc))
          .toList();

      reports.sort(
            (a, b) => (b.createdAt ?? DateTime(2000))
            .compareTo(a.createdAt ?? DateTime(2000)),
      );

      return reports;
    });
  }

  Future<void> updateReportStatus(
      String reportId,
      String status,
      ) async {
    if (!WardlyConstants.reportStatuses.contains(status)) {
      throw ArgumentError('Invalid report status');
    }

    await db.collection('reports').doc(reportId).update({
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteReport(String reportId) async {
    await db.collection('reports').doc(reportId).delete();
  }
}
