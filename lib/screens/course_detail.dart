import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/gestures.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/course_model.dart';
import '../models/chat_model.dart';
import '../services/database_service.dart';
import 'checkout_screen.dart';
import 'course_player.dart';
import 'tutor_profile_view.dart';
import 'chat_screen.dart';

class CourseDetailPage extends StatelessWidget {
  final CourseModel course;

  const CourseDetailPage({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF1C1D1F),
        elevation: 0,
        leading: const BackButton(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined, color: Colors.white),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.favorite_border, color: Colors.white),
            onPressed: () async {
              final user = FirebaseAuth.instance.currentUser;
              if (user != null) {
                final dbService = Provider.of<DatabaseService>(
                  context,
                  listen: false,
                );
                await dbService.addToWishlist(user.uid, course);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Added to Wishlist!')),
                  );
                }
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Video/Image Header Section
            Container(
              width: double.infinity,
              color: const Color(0xFF1C1D1F),
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.white24),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Image.network(
                        course.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey[900],
                            child: const Icon(
                              Icons.broken_image,
                              color: Colors.white54,
                              size: 40,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    course.title,
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    course.subtitle,
                    style: GoogleFonts.inter(color: Colors.white, fontSize: 16),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Text(
                        course.rating.toString(),
                        style: GoogleFonts.inter(
                          color: const Color(0xFFF3CA8C),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.star,
                        size: 14,
                        color: Color(0xFFF3CA8C),
                      ),
                      const Icon(
                        Icons.star,
                        size: 14,
                        color: Color(0xFFF3CA8C),
                      ),
                      const Icon(
                        Icons.star,
                        size: 14,
                        color: Color(0xFFF3CA8C),
                      ),
                      const Icon(
                        Icons.star,
                        size: 14,
                        color: Color(0xFFF3CA8C),
                      ),
                      const Icon(
                        Icons.star_half,
                        size: 14,
                        color: Color(0xFFF3CA8C),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '(${course.reviews} ratings)',
                        style: GoogleFonts.inter(
                          color: const Color(0xFFCEC0FC),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  RichText(
                    text: TextSpan(
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                      children: [
                        const TextSpan(text: 'Created by '),
                        TextSpan(
                          text: course.tutorName,
                          style: const TextStyle(
                            color: Color(0xFFCEC0FC),
                            decoration: TextDecoration.underline,
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      TutorProfileView(tutorId: course.tutorId),
                                ),
                              );
                            },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // 2. Price Section
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '\$${course.price}',
                    style: GoogleFonts.inter(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1C1D1F),
                    ),
                  ),
                  const SizedBox(height: 16),
                  StreamBuilder<List<CourseModel>>(
                    stream: Provider.of<DatabaseService>(context, listen: false)
                        .getPurchasedCourses(
                          FirebaseAuth.instance.currentUser?.uid ?? '',
                        ),
                    builder: (context, snapshot) {
                      final purchasedCourses = snapshot.data ?? [];
                      final isPurchased = purchasedCourses.any(
                        (c) => c.id == course.id,
                      );

                      if (isPurchased) {
                        return Column(
                          children: [
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          CoursePlayerPage(course: course),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF1C1D1F),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                                child: Text(
                                  'Start Learning',
                                  style: GoogleFonts.inter(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: () async {
                                  final user =
                                      FirebaseAuth.instance.currentUser;
                                  if (user != null) {
                                    final dbService =
                                        Provider.of<DatabaseService>(
                                          context,
                                          listen: false,
                                        );
                                    final roomId = await dbService
                                        .createOrGetChatRoom(
                                          studentId: user.uid,
                                          tutorId: course.tutorId,
                                          studentName:
                                              user.displayName ?? 'Student',
                                          tutorName: course.tutorName,
                                          studentImage: user.photoURL ?? '',
                                          tutorImage: course.tutorImage,
                                          courseId: course.id,
                                        );

                                    // Fetch the actual room data for the screen
                                    // Better to just push with IDs or a placeholder room
                                    if (context.mounted) {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => ChatScreen(
                                            chatRoom: ChatRoomModel(
                                              id: roomId,
                                              studentId: user.uid,
                                              tutorId: course.tutorId,
                                              studentName:
                                                  user.displayName ?? 'Student',
                                              tutorName: course.tutorName,
                                              studentImage: user.photoURL ?? '',
                                              tutorImage: course.tutorImage,
                                              courseId: course.id,
                                              lastMessage: '',
                                              lastMessageTime: DateTime.now(),
                                            ),
                                          ),
                                        ),
                                      );
                                    }
                                  }
                                },
                                icon: const Icon(Icons.chat_outlined, size: 20),
                                label: Text(
                                  'Chat with Tutor',
                                  style: GoogleFonts.inter(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFF5624D0),
                                  side: const BorderSide(
                                    color: Color(0xFF5624D0),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      }

                      return Column(
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        CheckoutScreen(course: course),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF5624D0),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              child: Text(
                                'Buy now',
                                style: GoogleFonts.inter(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: () async {
                                final user = FirebaseAuth.instance.currentUser;
                                if (user != null) {
                                  final dbService =
                                      Provider.of<DatabaseService>(
                                        context,
                                        listen: false,
                                      );
                                  await dbService.addToCart(user.uid, course);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Added to Cart!'),
                                      ),
                                    );
                                  }
                                }
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF1C1D1F),
                                side: const BorderSide(
                                  color: Color(0xFF1C1D1F),
                                  width: 1,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              child: Text(
                                'Add to cart',
                                style: GoogleFonts.inter(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),

            const Divider(height: 1, thickness: 1, color: Color(0xFFD1D7DC)),

            // 3. What you'll learn
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'What you\'ll learn',
                    style: GoogleFonts.inter(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1C1D1F),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildLearningPoint(
                    'Understand the fundamentals of the subject matter deeply.',
                  ),
                  _buildLearningPoint(
                    'Apply modern tools and techniques to real-world problems.',
                  ),
                  _buildLearningPoint(
                    'Master advanced concepts with step-by-step guidance.',
                  ),
                  _buildLearningPoint(
                    'Build professional projects from scratch.',
                  ),
                ],
              ),
            ),

            const Divider(height: 1, thickness: 1, color: Color(0xFFD1D7DC)),

            // 4. Curriculum
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Curriculum',
                    style: GoogleFonts.inter(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1C1D1F),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (course.sections.isEmpty)
                    Text(
                      'No curriculum details available yet.',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: const Color(0xFF6A6F73),
                        fontStyle: FontStyle.italic,
                      ),
                    )
                  else
                    ...course.sections.map((section) {
                      return _buildCurriculumSection(section);
                    }),
                ],
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildLearningPoint(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check, size: 16, color: Color(0xFF6A6F73)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: const Color(0xFF1C1D1F),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurriculumSection(SectionModel section) {
    return Theme(
      data: ThemeData().copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        title: Text(
          section.title,
          style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Text(
          '${section.lessons.length} lectures',
          style: GoogleFonts.inter(
            fontSize: 12,
            color: const Color(0xFF6A6F73),
          ),
        ),
        children: [
          ...section.lessons.map((lesson) {
            return ListTile(
              leading: const Icon(Icons.play_circle_outline, size: 20),
              title: Text(lesson.title, style: GoogleFonts.inter(fontSize: 14)),
              trailing: const Text(
                'Video',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              dense: true,
            );
          }),
          if (section.quiz != null)
            ListTile(
              leading: const Icon(Icons.quiz_outlined, size: 20),
              title: Text(
                section.quiz!.title,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              trailing: const Text(
                'Quiz',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              dense: true,
            ),
        ],
      ),
    );
  }
}
