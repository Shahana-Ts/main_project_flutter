import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/course_model.dart';
import '../services/database_service.dart';
import 'course_player.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../widgets/shimmer_widgets.dart';
import 'package:animate_do/animate_do.dart';

class MyCoursesPage extends StatefulWidget {
  const MyCoursesPage({super.key});

  @override
  State<MyCoursesPage> createState() => _MyCoursesPageState();
}

class _MyCoursesPageState extends State<MyCoursesPage> {
  late Stream<List<CourseModel>> _purchasedCoursesStream;

  @override
  void initState() {
    super.initState();
    _purchasedCoursesStream = Provider.of<DatabaseService>(
      context,
      listen: false,
    ).getPurchasedCourses(FirebaseAuth.instance.currentUser?.uid ?? '');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        title: FadeInLeft(
          child: Text(
            'My Learning',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1C1D1F),
              fontSize: 24,
            ),
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        automaticallyImplyLeading: false,
      ),
      body: StreamBuilder<List<CourseModel>>(
        stream: _purchasedCoursesStream,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: 3,
              itemBuilder: (context, index) => const MyCourseCardShimmer(),
            );
          }
          final courses = snapshot.data!;
          if (courses.isEmpty) {
            return FadeIn(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: const Color(0xFFA435F0).withOpacity(0.05),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.play_lesson_outlined,
                          size: 80,
                          color: Color(0xFFA435F0),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Start your learning journey',
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF1C1D1F),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "You haven't purchased any courses yet. Explore our marketplace to find the perfect course for you!",
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          color: const Color(0xFF6A6F73),
                          fontSize: 15,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 32),
                      ElevatedButton(
                        onPressed: () {
                          // This should ideally navigate back to the featured tab
                          // or a search page. For now, we'll assume the user
                          // can use the navigation bar.
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1C1D1F),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32,
                            vertical: 16,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          'Browse Courses',
                          style: GoogleFonts.inter(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: courses.length,
            itemBuilder: (context, index) {
              final course = courses[index];
              return FadeInUp(
                delay: Duration(milliseconds: index * 100),
                duration: const Duration(milliseconds: 500),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFEDEFF1)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 15,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                CoursePlayerPage(course: course),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  height: 100,
                                  width: 100,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: const Color(0xFFEDEFF1),
                                    ),
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: CachedNetworkImage(
                                    imageUrl: course.imageUrl,
                                    fit: BoxFit.cover,
                                    placeholder: (context, url) =>
                                        const ShimmerLoading(
                                          width: double.infinity,
                                          height: double.infinity,
                                        ),
                                    errorWidget: (context, url, error) =>
                                        const Icon(
                                          Icons.school,
                                          color: Color(0xFF6A6F73),
                                          size: 30,
                                        ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        course.title,
                                        style: GoogleFonts.poppins(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: const Color(0xFF1C1D1F),
                                          height: 1.3,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: course.progress >= 1.0
                                                  ? const Color(0xFFE1F9EB)
                                                  : const Color(0xFFF3EFFF),
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              course.progress >= 1.0
                                                  ? 'COMPLETED'
                                                  : 'IN PROGRESS',
                                              style: GoogleFonts.inter(
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                                color: course.progress >= 1.0
                                                    ? const Color(0xFF00582D)
                                                    : const Color(0xFF5624D0),
                                                letterSpacing: 0.5,
                                              ),
                                            ),
                                          ),
                                          const Spacer(),
                                          Text(
                                            '${(course.progress * 100).toInt()}%',
                                            style: GoogleFonts.inter(
                                              fontSize: 13,
                                              fontWeight: FontWeight.bold,
                                              color: const Color(0xFF1C1D1F),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            // Modern Progress Pill
                            LayoutBuilder(
                              builder: (context, constraints) {
                                final double maxWidth = constraints.maxWidth;
                                final double progressWidth =
                                    (maxWidth * course.progress).clamp(
                                      0.0,
                                      maxWidth,
                                    );

                                return Stack(
                                  children: [
                                    Container(
                                      height: 8,
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF3EFFF),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ),
                                    AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 500,
                                      ),
                                      height: 8,
                                      width: progressWidth,
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          colors: [
                                            Color(0xFF5624D0),
                                            Color(0xFFA435F0),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(4),
                                        boxShadow: [
                                          if (course.progress > 0)
                                            BoxShadow(
                                              color: const Color(
                                                0xFF5624D0,
                                              ).withOpacity(0.3),
                                              blurRadius: 4,
                                              offset: const Offset(0, 2),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                const Icon(
                                  Icons.play_circle_fill,
                                  size: 16,
                                  color: Color(0xFF5624D0),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  course.progress >= 1.0
                                      ? 'Finished'
                                      : 'Resume Learning',
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    color: const Color(0xFF5624D0),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
