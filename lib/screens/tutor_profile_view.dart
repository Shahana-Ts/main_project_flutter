import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/user_model.dart';
import '../models/course_model.dart';
import '../services/database_service.dart';
import 'course_detail.dart';

class TutorProfileView extends StatelessWidget {
  final String tutorId;
  const TutorProfileView({super.key, required this.tutorId});

  @override
  Widget build(BuildContext context) {
    final dbService = Provider.of<DatabaseService>(context, listen: false);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const BackButton(color: Color(0xFF1C1D1F)),
        title: Text(
          'Instructor Profile',
          style: GoogleFonts.inter(
            color: const Color(0xFF1C1D1F),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: FutureBuilder<UserModel?>(
        future: dbService.getUser(tutorId),
        builder: (context, userSnapshot) {
          if (userSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final user = userSnapshot.data;
          if (user == null) {
            return const Center(child: Text('Instructor not found'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: Photo and Basic Info
                Row(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundImage: NetworkImage(
                        user.profileImageUrl ??
                            'https://ui-avatars.com/api/?name=${user.fullName}&background=random',
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.fullName,
                            style: GoogleFonts.inter(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            user.specialization ?? 'Expert Instructor',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              color: const Color(0xFF6A6F73),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            user.qualification ?? '',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // Bio Section
                Text(
                  'About Me',
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  user.bio ?? 'No bio provided.',
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    color: const Color(0xFF1C1D1F),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),

                // Experience Section
                if (user.experience != null && user.experience!.isNotEmpty) ...[
                  Text(
                    'Experience',
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    user.experience!,
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      color: const Color(0xFF1C1D1F),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],

                // Courses Section
                Text(
                  'My Courses',
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                StreamBuilder<List<CourseModel>>(
                  stream: dbService.getTutorCourses(tutorId),
                  builder: (context, courseSnapshot) {
                    if (!courseSnapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final courses = courseSnapshot.data!
                        .where((c) => c.isApproved)
                        .toList();

                    if (courses.isEmpty) {
                      return const Text('No approved courses yet.');
                    }

                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: courses.length,
                      separatorBuilder: (context, index) => const Divider(),
                      itemBuilder: (context, index) {
                        final course = courses[index];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Image.network(
                            course.imageUrl,
                            width: 80,
                            height: 45,
                            fit: BoxFit.cover,
                          ),
                          title: Text(
                            course.title,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text('\$${course.price}'),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    CourseDetailPage(course: course),
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
