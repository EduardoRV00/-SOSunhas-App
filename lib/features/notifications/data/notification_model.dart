class NotificationModel {
  final String id;
  final String title;
  final String message;
  final DateTime dateTime;

  NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.dateTime,
  });

  factory NotificationModel.fromMap(String id, Map<String, dynamic> map) {
    return NotificationModel(
      id: id,
      title: map['title'] ?? '',
      message: map['message'] ?? '',
      dateTime: DateTime.tryParse(map['dateTime'] ?? '') ?? DateTime.now(),
    );
  }
}
