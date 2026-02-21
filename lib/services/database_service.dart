import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/course_model.dart';
import '../models/chat_model.dart';
import '../models/schedule_model.dart';
import '../models/user_model.dart';
import '../models/qa_model.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // --- Configuration ---

  // --- Courses ---
  Stream<List<CourseModel>> getCourses() {
    return _db
        .collection('courses')
        .where('isApproved', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => CourseModel.fromMap(doc.data(), doc.id))
              .toList();
        });
  }

  Stream<List<CourseModel>> getPendingCourses() {
    return _db
        .collection('courses')
        .where('isApproved', isEqualTo: false)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => CourseModel.fromMap(doc.data(), doc.id))
              .toList();
        });
  }

  Stream<List<CourseModel>> getTutorCourses(String tutorId) {
    return _db
        .collection('courses')
        .where('tutorId', isEqualTo: tutorId)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => CourseModel.fromMap(doc.data(), doc.id))
              .toList();
        });
  }

  Future<void> approveCourse(String courseId) async {
    await _db.collection('courses').doc(courseId).update({
      'isApproved': true,
      'rejectionReason':
          FieldValue.delete(), // Clear rejection reason on approval
    });
  }

  Future<void> rejectCourse(String courseId, String reason) async {
    await _db.collection('courses').doc(courseId).update({
      'isApproved': false,
      'rejectionReason': reason,
    });
  }

  Future<void> resubmitCourse(String courseId) async {
    await _db.collection('courses').doc(courseId).update({
      'isApproved': false,
      'rejectionReason': FieldValue.delete(),
    });
  }

  Future<void> deleteCourse(String courseId) async {
    await _db.collection('courses').doc(courseId).delete();
  }

  Future<void> addCourse(CourseModel course) async {
    await _db.collection('courses').add(course.toMap());
  }

  Future<void> updateCourse(CourseModel course) async {
    final data = course.toMap();
    // Prevent overwriting statistics fields that are managed by purchase logic
    data.remove('enrollments');
    data.remove('revenue');
    await _db.collection('courses').doc(course.id).update(data);
  }

  // --- Users/Tutors ---
  Stream<List<UserModel>> getTutors() {
    return _db
        .collection('users')
        .where('role', isEqualTo: 'Tutor')
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => UserModel.fromMap(doc.data()))
              .toList();
        });
  }

  Stream<int> getStudentsCount() {
    return _db
        .collection('users')
        .where('role', isEqualTo: 'Student')
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  Stream<int> getTutorsCount() {
    return _db
        .collection('users')
        .where('role', isEqualTo: 'Tutor')
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  Stream<int> getPendingCoursesCount() {
    return _db
        .collection('courses')
        .where('isApproved', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  Stream<List<UserModel>> getAllUsers() {
    return _db.collection('users').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => UserModel.fromMap(doc.data())).toList();
    });
  }

  Future<UserModel?> getUser(String uid) async {
    DocumentSnapshot doc = await _db.collection('users').doc(uid).get();
    if (doc.exists) {
      return UserModel.fromMap(doc.data() as Map<String, dynamic>);
    }
    return null;
  }

  Future<void> updateUserPortfolio(
    String uid,
    Map<String, dynamic> data,
  ) async {
    await _db.collection('users').doc(uid).update({
      ...data,
      'hasPortfolio': true,
    });
  }

  // --- Chats ---
  Stream<List<ChatRoomModel>> getChatRooms(String userId) {
    return _db
        .collection('chat_rooms')
        .where('participants', arrayContains: userId)
        .snapshots()
        .map((snapshot) {
          final rooms = snapshot.docs
              .map((doc) => ChatRoomModel.fromMap(doc.data(), doc.id))
              .toList();

          // Sort locally to avoid needing a Firestore composite index
          rooms.sort((a, b) => b.lastMessageTime.compareTo(a.lastMessageTime));
          return rooms;
        });
  }

  Stream<List<MessageModel>> getMessages(String chatRoomId) {
    return _db
        .collection('chat_rooms')
        .doc(chatRoomId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => MessageModel.fromMap(doc.data(), doc.id))
              .toList();
        });
  }

  Future<void> sendMessage({
    required String chatRoomId,
    required String text,
    required String senderId,
  }) async {
    final message = MessageModel(
      id: '',
      senderId: senderId,
      text: text,
      timestamp: DateTime.now(),
    );

    await _db
        .collection('chat_rooms')
        .doc(chatRoomId)
        .collection('messages')
        .add(message.toMap());

    // Update last message in room
    await _db.collection('chat_rooms').doc(chatRoomId).update({
      'lastMessage': text,
      'lastMessageTime': FieldValue.serverTimestamp(),
    });
  }

  Future<String> createOrGetChatRoom({
    required String studentId,
    required String tutorId,
    required String studentName,
    required String tutorName,
    required String studentImage,
    required String tutorImage,
    required String courseId,
  }) async {
    // Check if room already exists
    final existing = await _db
        .collection('chat_rooms')
        .where('studentId', isEqualTo: studentId)
        .where('tutorId', isEqualTo: tutorId)
        .where('courseId', isEqualTo: courseId)
        .get();

    if (existing.docs.isNotEmpty) {
      return existing.docs.first.id;
    }

    // Create new room
    final docRef = await _db.collection('chat_rooms').add({
      'studentId': studentId,
      'tutorId': tutorId,
      'studentName': studentName,
      'tutorName': tutorName,
      'studentImage': studentImage,
      'tutorImage': tutorImage,
      'courseId': courseId,
      'participants': [studentId, tutorId],
      'lastMessage': 'Chat started',
      'lastMessageTime': FieldValue.serverTimestamp(),
      'unreadCount': 0,
    });

    return docRef.id;
  }

  // --- Support ---
  Future<void> submitContactForm({
    required String userId,
    required String subject,
    required String message,
  }) async {
    await _db.collection('support_tickets').add({
      'userId': userId,
      'subject': subject,
      'message': message,
      'status': 'Open',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // --- Schedules ---
  Stream<List<ScheduleItem>> getSchedules(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('schedules')
        .orderBy('time')
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => ScheduleItem.fromMap(doc.data(), doc.id))
              .toList();
        });
  }

  Future<void> addSchedule(String userId, ScheduleItem item) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('schedules')
        .add(item.toMap());
  }

  // --- Wishlist, Cart & Purchases ---
  Future<void> addToWishlist(String userId, CourseModel course) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('wishlist')
        .doc(course.id)
        .set(course.toMap());
  }

  Future<void> addToCart(String userId, CourseModel course) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('cart')
        .doc(course.id)
        .set(course.toMap());
  }

  Future<void> purchaseCourse(String userId, CourseModel course) async {
    final userDoc = await _db.collection('users').doc(userId).get();
    final userData = userDoc.data();
    final userName = userData?['name'] ?? 'Anonymous';
    final userEmail = userData?['email'] ?? '';
    final userImage = userData?['imageUrl'] ?? '';

    // Store minimal info in purchased_courses to avoid stale data
    await _db
        .collection('users')
        .doc(userId)
        .collection('purchased_courses')
        .doc(course.id)
        .set({
          'courseId': course.id,
          'purchaseDate': FieldValue.serverTimestamp(),
          'progress': 0.0,
          // We keep basic info as fallback
          'title': course.title,
          'imageUrl': course.imageUrl,
          'tutorName': course.tutorName,
        });

    // Add to course-specific enrollments list (Tutor's view)
    await _db
        .collection('courses')
        .doc(course.id)
        .collection('enrollments')
        .doc(userId)
        .set({
          'userId': userId,
          'userName': userName,
          'userEmail': userEmail,
          'userImageUrl': userImage,
          'purchaseDate': FieldValue.serverTimestamp(),
          'pricePaid': course.price,
          'progress': 0.0,
        });

    // Remove from cart if it was there
    await _db
        .collection('users')
        .doc(userId)
        .collection('cart')
        .doc(course.id)
        .delete();

    // Increment enrollment count and revenue on the course document
    await _db.collection('courses').doc(course.id).update({
      'enrollments': FieldValue.increment(1),
      'revenue': FieldValue.increment(course.price),
    });
  }

  Stream<List<CourseModel>> getWishlist(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('wishlist')
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => CourseModel.fromMap(doc.data(), doc.id))
              .toList();
        });
  }

  Stream<List<CourseModel>> getCart(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('cart')
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => CourseModel.fromMap(doc.data(), doc.id))
              .toList();
        });
  }

  Stream<List<CourseModel>> getPurchasedCourses(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('purchased_courses')
        .snapshots()
        .asyncMap((snapshot) async {
          final List<CourseModel> livePurchasedCourses = [];

          for (var doc in snapshot.docs) {
            final purchaseData = doc.data();
            final progress = (purchaseData['progress'] ?? 0.0).toDouble();

            // Try to fetch live course data
            final courseDoc = await _db.collection('courses').doc(doc.id).get();

            if (courseDoc.exists) {
              final liveCourse = CourseModel.fromMap(courseDoc.data()!, doc.id);
              livePurchasedCourses.add(liveCourse.copyWith(progress: progress));
            } else {
              // Fallback to stale data if course doc is missing
              livePurchasedCourses.add(
                CourseModel.fromMap(purchaseData, doc.id),
              );
            }
          }

          return livePurchasedCourses;
        });
  }

  // --- Gamification ---
  Future<void> addPoints(String userId, int amount) async {
    await _db.collection('users').doc(userId).update({
      'points': FieldValue.increment(amount),
    });
  }

  Future<void> awardBadge(String userId, String badge) async {
    await _db.collection('users').doc(userId).update({
      'badges': FieldValue.arrayUnion([badge]),
    });
  }

  Future<void> updateStreak(String userId, int newStreak) async {
    await _db.collection('users').doc(userId).update({
      'streak': newStreak,
      'lastLogin': FieldValue.serverTimestamp(),
    });
  }

  // --- Q&A (Shared for Sessions & Courses) ---
  Future<void> postQuestion({
    required String targetType, // 'live_sessions' or 'courses'
    required String targetId,
    required QAQuestionModel question,
  }) async {
    await _db
        .collection(targetType)
        .doc(targetId)
        .collection('questions')
        .add(question.toMap());
  }

  Future<void> upvoteQuestion({
    required String targetType,
    required String targetId,
    required String questionId,
  }) async {
    await _db
        .collection(targetType)
        .doc(targetId)
        .collection('questions')
        .doc(questionId)
        .update({'upvotes': FieldValue.increment(1)});
  }

  Stream<List<QAQuestionModel>> getQuestions({
    required String targetType,
    required String targetId,
  }) {
    return _db
        .collection(targetType)
        .doc(targetId)
        .collection('questions')
        .orderBy('upvotes', descending: true)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => QAQuestionModel.fromMap(doc.data(), doc.id))
              .toList();
        });
  }

  Future<void> markQuestionAsAnswered({
    required String targetType,
    required String targetId,
    required String questionId,
  }) async {
    await _db
        .collection(targetType)
        .doc(targetId)
        .collection('questions')
        .doc(questionId)
        .update({'isAnswered': true});
  }

  // --- Progress Tracking ---
  Future<void> updateLessonCompletion({
    required String userId,
    required String courseId,
    required String sectionTitle,
    required String lessonTitle,
    required bool isCompleted,
  }) async {
    final progressDoc = _db
        .collection('users')
        .doc(userId)
        .collection('course_progress')
        .doc(courseId);

    await progressDoc.set({
      'lessons': {'${sectionTitle}_$lessonTitle': isCompleted},
      'lastUpdated': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    // After updating lesson, recalculate overall progress
    await _recalculateCourseProgress(userId, courseId);
  }

  Future<void> _recalculateCourseProgress(
    String userId,
    String courseId,
  ) async {
    // 1. Get course total lessons count
    final courseDoc = await _db.collection('courses').doc(courseId).get();
    if (!courseDoc.exists) return;

    final courseData = courseDoc.data() as Map<String, dynamic>;
    int totalLessons = 0;
    final sections = courseData['sections'] as List<dynamic>? ?? [];
    for (var section in sections) {
      final lessons = section['lessons'] as List<dynamic>? ?? [];
      totalLessons += lessons.length;
    }

    if (totalLessons == 0) return;

    // 2. Get completed lessons count
    final progressDoc = await _db
        .collection('users')
        .doc(userId)
        .collection('course_progress')
        .doc(courseId)
        .get();

    if (!progressDoc.exists) return;

    final progressData = progressDoc.data() as Map<String, dynamic>;
    final lessonsStatus =
        progressData['lessons'] as Map<String, dynamic>? ?? {};
    int completedCount = lessonsStatus.values.where((v) => v == true).length;

    double progressPercentage = completedCount / totalLessons;

    // 3. Update the purchased course progress (Student's view)
    await _db
        .collection('users')
        .doc(userId)
        .collection('purchased_courses')
        .doc(courseId)
        .update({'progress': progressPercentage});

    // 4. Update the enrollment record (Tutor's view)
    // We use try-catch because the enrollment record might not exist for old data
    try {
      await _db
          .collection('courses')
          .doc(courseId)
          .collection('enrollments')
          .doc(userId)
          .update({'progress': progressPercentage});
    } catch (e) {
      // Ignore if record doesn't exist
    }
  }

  Stream<Map<String, dynamic>> getCourseProgress(
    String userId,
    String courseId,
  ) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('course_progress')
        .doc(courseId)
        .snapshots()
        .map((snap) => snap.data() ?? {});
  }

  // --- Tutor Performance & Stats ---
  Stream<Map<String, dynamic>> getTutorStats(String tutorId) {
    return _db
        .collection('courses')
        .where('tutorId', isEqualTo: tutorId)
        .snapshots()
        .map((snapshot) {
          double totalRevenue = 0.0;
          int totalEnrollments = 0;
          double totalRating = 0.0;
          int ratedCourses = 0;
          List<Map<String, dynamic>> courseStats = [];

          for (var doc in snapshot.docs) {
            final data = doc.data();
            final revenue = (data['revenue'] ?? 0.0).toDouble();
            final int enrollments = (data['enrollments'] ?? 0).toInt();
            final double rating = (data['rating'] ?? 0.0).toDouble();

            totalRevenue += revenue;
            totalEnrollments += enrollments;

            if (rating > 0) {
              totalRating += rating;
              ratedCourses++;
            }

            courseStats.add({
              'id': doc.id,
              'title': data['title'] ?? 'Untitled Course',
              'revenue': revenue,
              'enrollments': enrollments,
              'rating': rating,
              'imageUrl': data['imageUrl'] ?? '',
            });
          }

          // Sort courseStats by enrollments for "Insights"
          courseStats.sort(
            (a, b) =>
                (b['enrollments'] as int).compareTo(a['enrollments'] as int),
          );

          return {
            'totalRevenue': totalRevenue,
            'totalEnrollments': totalEnrollments,
            'rating': ratedCourses > 0 ? totalRating / ratedCourses : 4.5,
            'courseStats': courseStats,
          };
        });
  }

  // --- Search & Filtering ---
  Stream<List<CourseModel>> searchCourses(String query, {String? category}) {
    Query q = _db.collection('courses').where('isApproved', isEqualTo: true);

    if (category != null && category != 'All') {
      q = q.where('category', isEqualTo: category);
    }

    return q.snapshots().map((snapshot) {
      final docs = snapshot.docs.map((doc) {
        return CourseModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();

      if (query.isEmpty) return docs;

      return docs.where((c) {
        return c.title.toLowerCase().contains(query.toLowerCase()) ||
            c.subtitle.toLowerCase().contains(query.toLowerCase());
      }).toList();
    });
  }

  // --- Audit Logging ---
  Future<void> logActivity({
    required String action,
    required String type,
    required String details,
    String? userEmail,
  }) async {
    await _db.collection('audit_logs').add({
      'action': action,
      'type': type,
      'details': details,
      'userEmail': userEmail ?? 'System',
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  // --- Announcements ---
  Future<void> sendAnnouncement({
    required String subject,
    required String body,
    required String authorEmail,
  }) async {
    await _db.collection('announcements').add({
      'subject': subject,
      'body': body,
      'authorEmail': authorEmail,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<Map<String, dynamic>>> getAnnouncements() {
    return _db
        .collection('announcements')
        .orderBy('timestamp', descending: true)
        .limit(5)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  // --- Admin Specific ---
  Stream<double> getTotalPlatformRevenue() {
    return _db.collection('courses').snapshots().map((snapshot) {
      double total = 0.0;
      for (var doc in snapshot.docs) {
        total += (doc.data()['revenue'] ?? 0.0).toDouble();
      }
      return total;
    });
  }

  Stream<List<CourseModel>> getAllCoursesStream() {
    return _db.collection('courses').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => CourseModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  Stream<List<Map<String, dynamic>>> getAuditLogs({int limit = 5}) {
    return _db
        .collection('audit_logs')
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  Stream<List<Map<String, dynamic>>> getCourseEnrollments(String courseId) {
    return _db
        .collection('courses')
        .doc(courseId)
        .collection('enrollments')
        .orderBy('purchaseDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }
}
