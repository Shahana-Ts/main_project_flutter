import 'package:flutter/material.dart';

class Course {
  final String id;
  final String title;
  final String subtitle;
  final String imageUrl;
  final double progress;
  final double rating;
  final int reviews;
  final Color color;
  final String duration;
  final String tutorName;
  final String tutorImage;

  Course({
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
  });
}

class Tutor {
  final String id;
  final String name;
  final String subject;
  final String imageUrl;
  final double rating;
  final bool isOnline;

  Tutor({
    required this.id,
    required this.name,
    required this.subject,
    required this.imageUrl,
    required this.rating,
    required this.isOnline,
  });
}

class ChatMessage {
  final String id;
  final String text;
  final DateTime time;
  final bool isMe;

  ChatMessage({
    required this.id,
    required this.text,
    required this.time,
    required this.isMe,
  });
}

class ChatSession {
  final String id;
  final String personName;
  final String personImage;
  final String lastMessage;
  final DateTime lastMessageTime;
  final int unreadCount;
  final bool isOnline;
  final List<ChatMessage> messages;

  ChatSession({
    required this.id,
    required this.personName,
    required this.personImage,
    required this.lastMessage,
    required this.lastMessageTime,
    required this.unreadCount,
    this.isOnline = false,
    required this.messages,
  });
}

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
}

class MockData {
  static final List<Course> courses = [
    Course(
      id: '1',
      title: 'Advanced Mathematics',
      subtitle: 'Chapter 4: Calculus',
      imageUrl:
          'https://images.unsplash.com/photo-1509228468518-180dd4864904?auto=format&fit=crop&q=80&w=400',
      progress: 0.75,
      rating: 4.8,
      reviews: 124,
      color: const Color(0xFF4A6CF7),
      duration: '45 mins',
      tutorName: 'Dr. Sarah Wilson',
      tutorImage:
          'https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&q=60&w=400',
    ),
    Course(
      id: '2',
      title: 'Physics Fundamentals',
      subtitle: 'Chapter 2: Kinematics',
      imageUrl:
          'https://images.unsplash.com/photo-1636466484294-1811163d6bb7?auto=format&fit=crop&q=80&w=400',
      progress: 0.45,
      rating: 4.6,
      reviews: 89,
      color: const Color(0xFFFF758C),
      duration: '30 mins',
      tutorName: 'Prof. James Chen',
      tutorImage:
          'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&q=60&w=400',
    ),
    Course(
      id: '3',
      title: 'UI/UX Design Masterclass',
      subtitle: 'Designing for Mobile',
      imageUrl:
          'https://images.unsplash.com/photo-1586717791821-3f44a563eb4c?auto=format&fit=crop&q=80&w=400',
      progress: 0.10,
      rating: 4.9,
      reviews: 450,
      color: const Color(0xFF6C63FF),
      duration: '12h 30m',
      tutorName: 'Alex Morgan',
      tutorImage:
          'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?auto=format&fit=crop&q=60&w=400',
    ),
    Course(
      id: '4',
      title: 'Python for Data Science',
      subtitle: 'Data Analysis with Pandas',
      imageUrl:
          'https://images.unsplash.com/photo-1526374965328-7f61d4dc18c5?auto=format&fit=crop&q=80&w=400',
      progress: 0.0,
      rating: 4.7,
      reviews: 890,
      color: const Color(0xFFFFD166),
      duration: '15h 45m',
      tutorName: 'Sarah Jenkins',
      tutorImage:
          'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?auto=format&fit=crop&q=60&w=400',
    ),
    Course(
      id: '5',
      title: 'Modern Web Development',
      subtitle: 'React & Next.js Guide',
      imageUrl:
          'https://images.unsplash.com/photo-1633356122544-f134324a6cee?auto=format&fit=crop&q=80&w=400',
      progress: 0.60,
      rating: 4.9,
      reviews: 1200,
      color: const Color(0xFF06D6A0),
      duration: '22h 10m',
      tutorName: 'David Miller',
      tutorImage:
          'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?auto=format&fit=crop&q=60&w=400',
    ),
    Course(
      id: '6',
      title: 'Artificial Intelligence',
      subtitle: 'Neural Networks 101',
      imageUrl:
          'https://images.unsplash.com/photo-1677442136019-21780ecad995?auto=format&fit=crop&q=80&w=400',
      progress: 0.35,
      rating: 5.0,
      reviews: 320,
      color: const Color(0xFF118AB2),
      duration: '8h 20m',
      tutorName: 'Dr. Emily Chen',
      tutorImage:
          'https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&q=60&w=400',
    ),
    Course(
      id: '7',
      title: 'Digital Marketing 2024',
      subtitle: 'SEO & Social Media',
      imageUrl:
          'https://images.unsplash.com/photo-1460925895917-afdab827c52f?auto=format&fit=crop&q=80&w=400',
      progress: 0.0,
      rating: 4.5,
      reviews: 670,
      color: const Color(0xFFEF476F),
      duration: '10h 15m',
      tutorName: 'Lisa Wong',
      tutorImage:
          'https://images.unsplash.com/photo-1517841905240-472988babdf9?auto=format&fit=crop&q=60&w=400',
    ),
  ];

  static final List<Tutor> tutors = [
    Tutor(
      id: '1',
      name: 'Sarah Wilson',
      subject: 'Mathematics',
      imageUrl:
          'https://img.freepik.com/free-photo/young-beautiful-woman-pink-warm-sweater-natural-look-smiling-portrait-isolated-long-hair_285396-896.jpg',
      rating: 4.9,
      isOnline: true,
    ),
    Tutor(
      id: '2',
      name: 'James Chen',
      subject: 'Physics',
      imageUrl:
          'https://img.freepik.com/free-photo/portrait-white-man-isolated_53876-40306.jpg',
      rating: 4.7,
      isOnline: false,
    ),
    Tutor(
      id: '3',
      name: 'Michael Brown',
      subject: 'English',
      imageUrl:
          'https://img.freepik.com/free-photo/handsome-young-man-with-new-stylish-haircut_176532-6633.jpg',
      rating: 4.8,
      isOnline: true,
    ),
  ];

  static final List<ScheduleItem> schedule = [
    ScheduleItem(
      id: '1',
      title: 'Calculus Review',
      subject: 'Math',
      time: DateTime.now().add(const Duration(hours: 2)),
      tutorName: 'Sarah Wilson',
      tutorImage:
          'https://img.freepik.com/free-photo/young-beautiful-woman-pink-warm-sweater-natural-look-smiling-portrait-isolated-long-hair_285396-896.jpg',
    ),
    ScheduleItem(
      id: '2',
      title: 'Essay Writing Workshop',
      subject: 'English',
      time: DateTime.now().add(const Duration(days: 1, hours: 4)),
      tutorName: 'Michael Brown',
      tutorImage:
          'https://img.freepik.com/free-photo/handsome-young-man-with-new-stylish-haircut_176532-6633.jpg',
    ),
  ];

  static final List<ChatSession> chats = [
    ChatSession(
      id: '1',
      personName: 'Dr. Sarah Wilson',
      personImage:
          'https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&q=60&w=400',
      lastMessage: 'How is your progress with the Calculus project?',
      lastMessageTime: DateTime.now().subtract(const Duration(minutes: 5)),
      unreadCount: 2,
      isOnline: true,
      messages: [
        ChatMessage(
          id: '1',
          text: 'Hi! Are you free for a call?',
          time: DateTime.now().subtract(const Duration(hours: 2)),
          isMe: false,
        ),
        ChatMessage(
          id: '2',
          text: 'Yes, sure!',
          time: DateTime.now().subtract(const Duration(hours: 1)),
          isMe: true,
        ),
        ChatMessage(
          id: '3',
          text: 'How is your progress with the Calculus project?',
          time: DateTime.now().subtract(const Duration(minutes: 5)),
          isMe: false,
        ),
      ],
    ),
    ChatSession(
      id: '2',
      personName: 'Prof. James Chen',
      personImage:
          'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&q=60&w=400',
      lastMessage: 'The assignment is due tonight.',
      lastMessageTime: DateTime.now().subtract(const Duration(hours: 3)),
      unreadCount: 0,
      isOnline: false,
      messages: [
        ChatMessage(
          id: '1',
          text: 'The assignment is due tonight.',
          time: DateTime.now().subtract(const Duration(hours: 3)),
          isMe: false,
        ),
      ],
    ),
    ChatSession(
      id: '3',
      personName: 'English Workshop Group',
      personImage:
          'https://images.unsplash.com/photo-1522202176988-66273c2fd55f?auto=format&fit=crop&q=60&w=400',
      lastMessage: 'Michael: Great work today everyone!',
      lastMessageTime: DateTime.now().subtract(const Duration(days: 1)),
      unreadCount: 0,
      isOnline: true,
      messages: [
        ChatMessage(
          id: '1',
          text: 'Great work today everyone!',
          time: DateTime.now().subtract(const Duration(days: 1)),
          isMe: false,
        ),
      ],
    ),
  ];
}
