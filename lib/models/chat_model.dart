import 'package:cloud_firestore/cloud_firestore.dart';

class ChatRoomModel {
  final String id;
  final String studentId;
  final String tutorId;
  final String studentName;
  final String tutorName;
  final String studentImage;
  final String tutorImage;
  final String courseId;
  final String lastMessage;
  final DateTime lastMessageTime;
  final int unreadCount;

  ChatRoomModel({
    required this.id,
    required this.studentId,
    required this.tutorId,
    required this.studentName,
    required this.tutorName,
    required this.studentImage,
    required this.tutorImage,
    required this.courseId,
    required this.lastMessage,
    required this.lastMessageTime,
    this.unreadCount = 0,
  });

  factory ChatRoomModel.fromMap(Map<String, dynamic> data, String id) {
    return ChatRoomModel(
      id: id,
      studentId: data['studentId'] ?? '',
      tutorId: data['tutorId'] ?? '',
      studentName: data['studentName'] ?? 'Student',
      tutorName: data['tutorName'] ?? 'Tutor',
      studentImage: data['studentImage'] ?? '',
      tutorImage: data['tutorImage'] ?? '',
      courseId: data['courseId'] ?? '',
      lastMessage: data['lastMessage'] ?? '',
      lastMessageTime:
          (data['lastMessageTime'] as Timestamp?)?.toDate() ?? DateTime.now(),
      unreadCount: data['unreadCount'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'studentId': studentId,
      'tutorId': tutorId,
      'studentName': studentName,
      'tutorName': tutorName,
      'studentImage': studentImage,
      'tutorImage': tutorImage,
      'courseId': courseId,
      'lastMessage': lastMessage,
      'lastMessageTime': Timestamp.fromDate(lastMessageTime),
      'unreadCount': unreadCount,
      'participants': [studentId, tutorId],
    };
  }
}

class MessageModel {
  final String id;
  final String senderId;
  final String text;
  final DateTime timestamp;

  MessageModel({
    required this.id,
    required this.senderId,
    required this.text,
    required this.timestamp,
  });

  factory MessageModel.fromMap(Map<String, dynamic> data, String id) {
    return MessageModel(
      id: id,
      senderId: data['senderId'] ?? '',
      text: data['text'] ?? '',
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'senderId': senderId,
      'text': text,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }
}
