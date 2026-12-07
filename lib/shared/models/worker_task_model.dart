
class WorkerTaskModel {
  final int taskId;
  final int? reportId;
  final String workerId;
  final String? assignedBy;
  final String title;
  final String? description;
  final String? location;
  final String status;
  final String? completionNotes;
  final String? completionImageUrl;
  final DateTime? assignedAt;
  final DateTime? completedAt;
  final String? reportStatus;
  final String? category;
  final String? citizenId;

  WorkerTaskModel({
    required this.taskId,
    this.reportId,
    required this.workerId,
    this.assignedBy,
    required this.title,
    this.description,
    this.location,
    required this.status,
    this.completionNotes,
    this.completionImageUrl,
    this.assignedAt,
    this.completedAt,
    this.reportStatus,
    this.category,
    this.citizenId,
  });

  factory WorkerTaskModel.fromJson(Map<String, dynamic> json) {
    return WorkerTaskModel(
      taskId: int.tryParse(json['TaskID'].toString()) ?? 0,

      reportId: json['ReportID'] == null
          ? null
          : int.tryParse(json['ReportID'].toString()),

      workerId: json['WorkerID']?.toString() ?? '',

      assignedBy: json['AssignedBy']?.toString(),

      title: json['Title']?.toString() ?? '',

      description: json['Description']?.toString(),

      location: json['Location']?.toString(),

      status: json['Status']?.toString() ?? 'Assigned',

      completionNotes: json['CompletionNotes']?.toString(),

      completionImageUrl: json['CompletionImageURL']?.toString(),

      assignedAt: json['AssignedAt'] == null
          ? null
          : DateTime.tryParse(json['AssignedAt'].toString()),

      completedAt: json['CompletedAt'] == null
          ? null
          : DateTime.tryParse(json['CompletedAt'].toString()),

      reportStatus: json['ReportStatus']?.toString(),

      category: json['ReportCategory']?.toString(),

      citizenId: json['CitizenID']?.toString(),
    );
  }

  // TASK STATUS CHECKS

  bool get isAssigned =>
      status.toLowerCase() == 'assigned';

  bool get isInProgress =>
      status.toLowerCase() == 'in progress';

  bool get isCompleted {
    final currentStatus = status.toLowerCase();

    return currentStatus == 'completed' ||
        currentStatus == 'completed - awaiting verification' ||
        currentStatus == 'verified';
  }

  bool get isCancelled =>
      status.toLowerCase() == 'cancelled';
}
