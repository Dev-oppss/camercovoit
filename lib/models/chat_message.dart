import 'package:nowa_runtime/nowa_runtime.dart';

@NowaGenerated()
class ChatMessage {
  ChatMessage({
    required this.id,
    required this.rideId,
    required this.senderId,
    required this.senderName,
    required this.text,
    required this.time,
    required this.isMe,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as String,
      rideId: json['rideId'] as String,
      senderId: json['senderId'] as String,
      senderName: json['senderName'] as String,
      text: json['text'] as String,
      time: json['time'] as String,
      isMe: json['isMe'] as bool,
    );
  }

  final String id;

  final String rideId;

  final String senderId;

  final String senderName;

  final String text;

  final String time;

  final bool isMe;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'rideId': rideId,
      'senderId': senderId,
      'senderName': senderName,
      'text': text,
      'time': time,
      'isMe': isMe,
    };
  }
}
