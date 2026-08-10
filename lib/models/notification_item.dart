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

  factory NotificationItem.fromSupabase(Map<String, dynamic> json) {
    return NotificationItem(
      id: json['id']?.toString() ?? '',
      title: json['titre'] as String? ?? json['title'] as String? ?? 'Notification',
      message: json['message'] as String? ?? json['contenu'] as String? ?? '',
      timeAgo: json['timeAgo'] as String? ?? 'Récemment',
      isRead: json['est_lu'] as bool? ?? json['isRead'] as bool? ?? false,
      type: json['type'] as String? ?? 'system',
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
