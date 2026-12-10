
class ReportModel {
  final String id;
  final String citizenId;

  final String title;
  final String category;
  final String description;
  final String location;

  final String municipalityId;
  final String municipality;
  final String wardNumber;

  final String status;
  final String? imageUrl;

  final String? assignedOfficerId;
  final String officerRemarks;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  final String? assignedWorkerId;
  final String? assignedWorkerName;
  final String? assignedWorkerEmail;

  // Latest worker task details
  final String? taskId;
  final String? taskStatus;
  final String? completionNotes;
  final String? completionImageUrl;
  final DateTime? completedAt;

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
    this.assignedOfficerId,
    this.officerRemarks = '',
    this.createdAt,
    this.updatedAt,
    this.assignedWorkerId,
    this.assignedWorkerName,
    this.assignedWorkerEmail,
    this.taskId,
    this.taskStatus,
    this.completionNotes,
    this.completionImageUrl,
    this.completedAt,
  });

  factory ReportModel.fromMap(Map<String, dynamic> data) {
    DateTime? parseDate(dynamic value) {
      if (value is DateTime) return value;
      if (value is String) return DateTime.tryParse(value);
      return null;
    }

    return ReportModel(
      id: (data['ReportID'] ?? data['id'] ?? '').toString(),

      citizenId:
      (data['CitizenID'] ?? data['citizenId'] ?? '').toString(),

      title: (data['Title'] ?? data['title'] ?? '').toString(),

      category:
      (data['Category'] ?? data['category'] ?? '').toString(),

      description:
      (data['Description'] ?? data['description'] ?? '').toString(),

      location:
      (data['Location'] ?? data['location'] ?? '').toString(),

      municipalityId:
      (data['MunicipalityID'] ?? data['municipalityId'] ?? '').toString(),

      municipality:
      (data['Municipality'] ?? data['municipality'] ?? '').toString(),

      wardNumber:
      (data['WardNumber'] ?? data['wardNumber'] ?? '').toString(),

      status:
      (data['Status'] ?? data['status'] ?? 'Pending').toString(),

      imageUrl:
      (data['ImageURL'] ?? data['imageUrl'])?.toString(),

      assignedOfficerId:
      (data['AssignedOfficerID'] ?? data['assignedOfficerId'])
          ?.toString(),

      officerRemarks:
      (data['OfficerRemarks'] ?? data['officerRemarks'] ?? '').toString(),

      createdAt:
      parseDate(data['CreatedAt'] ?? data['createdAt']),

      updatedAt:
      parseDate(data['UpdatedAt'] ?? data['updatedAt']),

      assignedWorkerId:
      (data['AssignedWorkerID'] ?? data['assignedWorkerId'])?.toString(),

      assignedWorkerName:
      (data['AssignedWorkerName'] ?? data['assignedWorkerName'])?.toString(),

      assignedWorkerEmail:
      (data['AssignedWorkerEmail'] ?? data['assignedWorkerEmail'])?.toString(),

      taskId:
      (data['TaskID'] ?? data['taskId'])?.toString(),

      taskStatus:
      (data['TaskStatus'] ?? data['taskStatus'])?.toString(),

      completionNotes:
      (data['CompletionNotes'] ?? data['completionNotes'])?.toString(),

      completionImageUrl:
      (data['CompletionImageURL'] ?? data['completionImageUrl'])?.toString(),

      completedAt:
      parseDate(data['CompletedAt'] ?? data['completedAt']),
    );
  }
}
