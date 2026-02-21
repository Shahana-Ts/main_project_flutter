import 'package:flutter/material.dart';

class CourseModel {
  final String id;
  final String title;
  final String subtitle;
  final String imageUrl;
  final double progress;
  final double rating;
  final int reviews;
  final int color; // Store as int
  final String duration;
  final String tutorName;
  final String tutorImage;
  final String tutorId; // Track the creator
  final bool isApproved; // For admin workflow
  final String? rejectionReason; // Feedback for tutor
  final double price; // Marketplace price
  final int enrollments; // Track total students
  final double revenue; // Track total earnings

  final List<SectionModel> sections;

  CourseModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.progress,
    required this.rating,
    required this.reviews,
    required this.color,
    required this.duration,
    required this.tutorName,
    required this.tutorImage,
    required this.tutorId,
    this.isApproved = false,
    this.rejectionReason,
    this.price = 0.0,
    this.enrollments = 0,
    this.revenue = 0.0,
    this.sections = const [],
  });

  factory CourseModel.fromMap(Map<String, dynamic> data, String documentId) {
    return CourseModel(
      id: documentId,
      title: data['title'] ?? '',
      subtitle: data['subtitle'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      progress: (data['progress'] ?? 0.0).toDouble(),
      rating: (data['rating'] ?? 0.0).toDouble(),
      reviews: data['reviews'] ?? 0,
      color: data['color'] ?? 0xFF4A6CF7,
      duration: data['duration'] ?? '',
      tutorName: data['tutorName'] ?? '',
      tutorImage: data['tutorImage'] ?? '',
      tutorId: data['tutorId'] ?? '',
      isApproved: data['isApproved'] ?? false,
      rejectionReason: data['rejectionReason'],
      price: (data['price'] ?? 0.0).toDouble(),
      enrollments: data['enrollments'] ?? 0,
      revenue: (data['revenue'] ?? 0.0).toDouble(),
      sections:
          (data['sections'] as List<dynamic>?)
              ?.map((s) => SectionModel.fromMap(s as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'subtitle': subtitle,
      'imageUrl': imageUrl,
      'progress': progress,
      'rating': rating,
      'reviews': reviews,
      'color': color,
      'duration': duration,
      'tutorName': tutorName,
      'tutorImage': tutorImage,
      'tutorId': tutorId,
      'isApproved': isApproved,
      'rejectionReason': rejectionReason,
      'price': price,
      'enrollments': enrollments,
      'revenue': revenue,
      'sections': sections.map((s) => s.toMap()).toList(),
    };
  }

  CourseModel copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? imageUrl,
    double? progress,
    double? rating,
    int? reviews,
    int? color,
    String? duration,
    String? tutorName,
    String? tutorImage,
    String? tutorId,
    bool? isApproved,
    String? rejectionReason,
    double? price,
    int? enrollments,
    double? revenue,
    List<SectionModel>? sections,
  }) {
    return CourseModel(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      imageUrl: imageUrl ?? this.imageUrl,
      progress: progress ?? this.progress,
      rating: rating ?? this.rating,
      reviews: reviews ?? this.reviews,
      color: color ?? this.color,
      duration: duration ?? this.duration,
      tutorName: tutorName ?? this.tutorName,
      tutorImage: tutorImage ?? this.tutorImage,
      tutorId: tutorId ?? this.tutorId,
      isApproved: isApproved ?? this.isApproved,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      price: price ?? this.price,
      enrollments: enrollments ?? this.enrollments,
      revenue: revenue ?? this.revenue,
      sections: sections ?? this.sections,
    );
  }

  Color get actualColor => Color(color);
}

class SectionModel {
  final String title;
  final List<LessonModel> lessons;
  final QuizModel? quiz;

  SectionModel({required this.title, this.lessons = const [], this.quiz});

  factory SectionModel.fromMap(Map<String, dynamic> data) {
    return SectionModel(
      title: data['title'] ?? '',
      lessons:
          (data['lessons'] as List<dynamic>?)
              ?.map((l) => LessonModel.fromMap(l as Map<String, dynamic>))
              .toList() ??
          [],
      quiz: data['quiz'] != null
          ? QuizModel.fromMap(data['quiz'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'lessons': lessons.map((l) => l.toMap()).toList(),
      'quiz': quiz?.toMap(),
    };
  }
}

class LessonModel {
  final String title;
  final String videoUrl;
  final bool isCompleted;

  LessonModel({
    required this.title,
    required this.videoUrl,
    this.isCompleted = false,
  });

  factory LessonModel.fromMap(Map<String, dynamic> data) {
    return LessonModel(
      title: data['title'] ?? '',
      videoUrl: data['videoUrl'] ?? '',
      isCompleted: data['isCompleted'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {'title': title, 'videoUrl': videoUrl, 'isCompleted': isCompleted};
  }
}

class QuizModel {
  final String title;
  final List<QuestionModel> questions;

  QuizModel({required this.title, required this.questions});

  factory QuizModel.fromMap(Map<String, dynamic> data) {
    return QuizModel(
      title: data['title'] ?? '',
      questions:
          (data['questions'] as List<dynamic>?)
              ?.map((q) => QuestionModel.fromMap(q as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'questions': questions.map((q) => q.toMap()).toList(),
    };
  }
}

class QuestionModel {
  final String question;
  final List<String> options;
  final int correctOptionIndex;

  QuestionModel({
    required this.question,
    required this.options,
    required this.correctOptionIndex,
  });

  factory QuestionModel.fromMap(Map<String, dynamic> data) {
    return QuestionModel(
      question: data['question'] ?? '',
      options: List<String>.from(data['options'] ?? []),
      correctOptionIndex: data['correctOptionIndex'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'question': question,
      'options': options,
      'correctOptionIndex': correctOptionIndex,
    };
  }
}
