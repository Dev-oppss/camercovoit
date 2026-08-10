import 'package:nowa_runtime/nowa_runtime.dart';

@NowaGenerated()
class NotificationItem {
  NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.timeAgo,
    this.isRead = false,
    required this.type,
  });

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    return NotificationItem(
      id: json['id'] as String,
      title: json['title'] as String,
      message: json['message'] as String,
      timeAgo: json['timeAgo'] as String,
      isRead: json['isRead'] as bool? ?? false,
      type: json['type'] as String,
    );
  }

  final String id;

  final String title;

  final String message;

  final String timeAgo;

  bool isRead;

  final String type;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'timeAgo': timeAgo,
      'isRead': isRead,
      'type': type,
    };
  }
}
