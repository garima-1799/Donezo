
class NotificationHistory {
  final int? id;
  final String taskId;
  final String title;
  final String message;
  final DateTime scheduledAt;
  final String status;
  final bool isRead;

  const NotificationHistory({
    this.id,
    required this.taskId,
    required this.title,
    required this.message,
    required this.scheduledAt,
    this.status = 'scheduled',
    this.isRead = false,
  });

  factory NotificationHistory.fromMap(Map<String, dynamic> map) {
    return NotificationHistory(
      id: map['id'] as int,
      taskId: map['task_id'] as String,
      title: map['title'] as String,
      message: map['message'] as String,
      scheduledAt: DateTime.parse(map['scheduled_at'] as String),
      status: map['status'] as String,
      isRead: (map['is_read'] as int) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'task_id': taskId,
      'title': title,
      'message': message,
      'scheduled_at': scheduledAt.toIso8601String(),
      'status': status,
      'is_read': isRead ? 1 : 0,
    };
  }
}
