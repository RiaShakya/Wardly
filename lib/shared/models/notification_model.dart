
class NotificationModel {
  final int notificationId;
  final String recipientId;
  final String title;
  final String message;
  final String? type;
  final int? relatedId;
  final bool isRead;
  final DateTime? createdAt;

  NotificationModel({
    required this.notificationId,
    required this.recipientId,
    required this.title,
    required this.message,
    this.type,
    this.relatedId,
    required this.isRead,
    this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      notificationId:
      int.tryParse(json['NotificationID'].toString()) ?? 0,
      recipientId: json['RecipientID']?.toString() ?? '',
      title: json['Title']?.toString() ?? '',
      message: json['Message']?.toString() ?? '',
      type: json['Type']?.toString(),
      relatedId: json['RelatedID'] == null
          ? null
          : int.tryParse(json['RelatedID'].toString()),
      isRead: json['IsRead'] == true,
      createdAt: json['CreatedAt'] == null
          ? null
          : DateTime.tryParse(json['CreatedAt'].toString()),
    );
  }
}
