
import '../models/report_model.dart';
import 'api_service.dart';

class ReportService {
  // ----------------------------------------------------
  // CITIZEN: Create a report.
  // ----------------------------------------------------

  Future<String> createReport({
    required String citizenId,
    required String title,
    required String category,
    required String description,
    required String location,
    required String municipalityId,
    required String municipality,
    required String wardNumber,
    String? imageUrl,
  }) async {
    // The backend gets the citizen ID from the verified Firebase token.
    // We do not trust a citizen ID sent by the Flutter app.

    final response = await ApiService.createReport(
      title: title,
      category: category,
      description: description,
      location: location,
      municipality: municipality,
      wardNumber: wardNumber,
      imageUrl: imageUrl,
    );

    final report = response['report'];

    if (report is Map && report['ReportID'] != null) {
      return report['ReportID'].toString();
    }

    if (report is Map && report['id'] != null) {
      return report['id'].toString();
    }

    throw Exception('Report was saved, but its ID was not returned.');
  }

  // ----------------------------------------------------
  // CITIZEN: Retrieve personal reports.
  // ----------------------------------------------------

  Stream<List<ReportModel>> myReports(String citizenId) {
    return Stream.fromFuture(
      ApiService.getMyReports(),
    ).map((reports) {
      final result = reports.map((item) {
        return ReportModel.fromMap(
          Map<String, dynamic>.from(item),
        );
      }).toList();

      result.sort(
            (a, b) => (b.createdAt ?? DateTime(2000))
            .compareTo(a.createdAt ?? DateTime(2000)),
      );

      return result;
    });
  }

  // ----------------------------------------------------
  // OFFICER: Retrieve all reports in the Officer's ward.
  // ----------------------------------------------------

  Stream<List<ReportModel>> allReports() {
    return Stream.fromFuture(
      ApiService.getOfficerReports(),
    ).map((reports) {
      final result = reports.map((item) {
        return ReportModel.fromMap(
          Map<String, dynamic>.from(item),
        );
      }).toList();

      result.sort(
            (a, b) => (b.createdAt ?? DateTime(2000))
            .compareTo(a.createdAt ?? DateTime(2000)),
      );

      return result;
    });
  }

  // ----------------------------------------------------
  // OFFICER: Retrieve reports for the logged-in Officer.
  // ----------------------------------------------------

  Stream<List<ReportModel>> reportsForWard({
    required String municipalityId,
    required String wardNumber,
  }) {
    // The backend automatically identifies the Officer's ward
    // using their authenticated SQL Server profile.
    // These existing parameters are retained for compatibility.

    return allReports();
  }

  // ----------------------------------------------------
  // OFFICER: Retrieve one report's complete details.
  // ----------------------------------------------------

  Future<ReportModel> getReportDetails(String reportId) async {
    final id = int.tryParse(reportId);

    if (id == null || id <= 0) {
      throw Exception('Invalid report ID.');
    }

    final reportData = await ApiService.getReportDetails(id);

    return ReportModel.fromMap(reportData);
  }

  // ----------------------------------------------------
  // OFFICER: Update report status.
  // ----------------------------------------------------


  Future<ReportModel> updateReportStatus(
      String reportId,
      String status, {
        String? officerRemarks,
        String? workerId,
      }) async {
    final id = int.tryParse(reportId);

    if (id == null) {
      throw Exception('Invalid report ID.');
    }

    final result = await ApiService.updateReportStatus(
      reportId: id,
      status: status,
      officerRemarks: officerRemarks,
      workerId: workerId,
    );

    return ReportModel.fromMap(result);
  }


  // ----------------------------------------------------
  // OFFICER: Update status and remarks using a ReportModel.
  // ----------------------------------------------------

  Future<ReportModel> saveOfficerChanges({
    required String reportId,
    required String status,
    required String officerRemarks,
  }) async {
    final id = int.tryParse(reportId);

    if (id == null || id <= 0) {
      throw Exception('Invalid report ID.');
    }

    final updatedReport = await ApiService.updateReportStatus(
      reportId: id,
      status: status,
      officerRemarks: officerRemarks,
    );

    return ReportModel.fromMap(updatedReport);
  }

  // ----------------------------------------------------
  // DELETE: Not connected yet.
  // ----------------------------------------------------

  Future<void> deleteReport(String reportId) async {
    throw UnimplementedError(
      'Report deletion will be connected when required.',
    );
  }
}
