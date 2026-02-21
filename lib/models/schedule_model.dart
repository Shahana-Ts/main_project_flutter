import 'package:cloud_firestore/cloud_firestore.dart';

class ScheduleItem {
  final String id;
  final String title;
  final String subject;
  final DateTime time;
  final String tutorName;
  final String tutorImage;

  ScheduleItem({
    required this.id,
    required this.title,
    required this.subject,
    required this.time,
    required this.tutorName,
    required this.tutorImage,
  });

  factory ScheduleItem.fromMap(Map<String, dynamic> data, String docId) {
    return ScheduleItem(
      id: docId,
      title: data['title'] ?? '',
      subject: data['subject'] ?? '',
      time: (data['time'] as Timestamp?)?.toDate() ?? DateTime.now(),
      tutorName: data['tutorName'] ?? '',
      tutorImage: data['tutorImage'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'subject': subject,
      'time': Timestamp.fromDate(time),
      'tutorName': tutorName,
      'tutorImage': tutorImage,
    };
  }
}
