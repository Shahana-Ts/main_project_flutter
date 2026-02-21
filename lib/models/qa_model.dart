import 'package:cloud_firestore/cloud_firestore.dart';

class QAQuestionModel {
  final String id;
  final String targetId; // Can be sessionId or courseId
  final String userId;
  final String userName;
  final String userImageUrl;
  final String text;
  final DateTime timestamp;
  final int upvotes;
  final bool isAnswered;

  QAQuestionModel({
    required this.id,
    required this.targetId,
    required this.userId,
    required this.userName,
    required this.userImageUrl,
    required this.text,
    required this.timestamp,
    this.upvotes = 0,
    this.isAnswered = false,
  });

  factory QAQuestionModel.fromMap(Map<String, dynamic> data, String id) {
    return QAQuestionModel(
      id: id,
      targetId:
          data['targetId'] ??
          data['sessionId'] ??
          '', // Support legacy 'sessionId'
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? '',
      userImageUrl: data['userImageUrl'] ?? '',
      text: data['text'] ?? '',
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      upvotes: data['upvotes'] ?? 0,
      isAnswered: data['isAnswered'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'targetId': targetId,
      'userId': userId,
      'userName': userName,
      'userImageUrl': userImageUrl,
      'text': text,
      'timestamp': Timestamp.fromDate(timestamp),
      'upvotes': upvotes,
      'isAnswered': isAnswered,
    };
  }
}
