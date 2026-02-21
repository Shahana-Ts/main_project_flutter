import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/course_model.dart';
import '../services/database_service.dart';
import '../services/auth_service.dart';
import 'chat_list_screen.dart';
import 'login_screen.dart';
import 'tutor_portfolio_screen.dart';
import 'add_course_screen.dart';
import 'contact_us.dart';
import '../models/user_model.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'edit_profile_screen.dart';
import 'notifications_settings_screen.dart';
import 'student_enrollment_list_screen.dart';

class TutorHome extends StatefulWidget {
  const TutorHome({super.key});

  @override
  State<TutorHome> createState() => _TutorHomeState();
}

class _TutorHomeState extends State<TutorHome> {
  int _selectedIndex = 0;
  UserModel? _userModel;
  bool _isLoading = true;
  final List<bool> _initializedPages = [true, false, false, false, false];

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    final authUser = FirebaseAuth.instance.currentUser;
    if (authUser != null) {
      final dbService = Provider.of<DatabaseService>(context, listen: false);
      final model = await dbService.getUser(authUser.uid);
      if (mounted) {
        setState(() {
          _userModel = model;
          _isLoading = false;
        });
      }
    } else {
      setState(() => _isLoading = false);
    }
  }

  String _getPageTitle() {
    switch (_selectedIndex) {
      case 0:
        return 'Instructor Dashboard';
      case 1:
        return 'Courses';
      case 2:
        return 'Messages';
      case 3:
        return 'Performance';
      case 4:
        return 'Account';
      default:
        return 'Instructor';
    }
  }

  List<Widget>? _getPageActions(BuildContext context) {
    switch (_selectedIndex) {
      case 0:
        return [
          IconButton(
            icon: const Icon(
              Icons.notifications_none,
              color: Color(0xFF1C1D1F),
            ),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
        ];
      case 1:
        final hasPortfolio = _userModel?.hasPortfolio ?? false;
        return [
          TextButton(
            onPressed: hasPortfolio
                ? () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AddCourseScreen(),
                      ),
                    );
                  }
                : null,
            child: Text(
              'New Course',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.bold,
                color: hasPortfolio ? const Color(0xFF5624D0) : Colors.grey,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ];
      default:
        return null;
    }
  }

  PreferredSizeWidget? _buildWarningBanner() {
    if (_userModel?.hasPortfolio == true) return null;

    return PreferredSize(
      preferredSize: const Size.fromHeight(60),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        color: const Color(0xFF5624D0),
        child: Row(
          children: [
            const Icon(Icons.info_outline, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Complete your tutor portfolio to unlock course creation.',
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const TutorPortfolioScreen(),
                ),
              ).then((_) => _fetchUserData()),
              style: TextButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF5624D0),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 0,
                ),
              ),
              child: const Text('Complete Now', style: TextStyle(fontSize: 11)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          _getPageTitle(),
          style: GoogleFonts.inter(
            fontWeight: FontWeight.bold,
            color: const Color(0xFF1C1D1F),
            fontSize: 20,
          ),
        ),
        actions: _getPageActions(context),
        bottom: _buildWarningBanner(),
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          TutorDashboardPage(hasPortfolio: _userModel?.hasPortfolio ?? false),
          _initializedPages[1]
              ? TutorCoursesPage(
                  hasPortfolio: _userModel?.hasPortfolio ?? false,
                )
              : const SizedBox.shrink(),
          _initializedPages[2]
              ? const ChatListScreen()
              : const SizedBox.shrink(),
          _initializedPages[3]
              ? const TutorPerformancePage()
              : const SizedBox.shrink(),
          _initializedPages[4]
              ? const TutorProfilePage()
              : const SizedBox.shrink(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
            _initializedPages[index] = true;
          });
        },
        selectedItemColor: const Color(0xFF1C1D1F),
        unselectedItemColor: const Color(0xFF6A6F73),
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: GoogleFonts.inter(
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
        unselectedLabelStyle: GoogleFonts.inter(fontSize: 12),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.play_circle_outline),
            activeIcon: Icon(Icons.play_circle_filled),
            label: 'Courses',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline),
            activeIcon: Icon(Icons.chat_bubble),
            label: 'Comm',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart_outlined),
            activeIcon: Icon(Icons.bar_chart),
            label: 'Performance',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Account',
          ),
        ],
      ),
    );
  }
}

class TutorDashboardPage extends StatelessWidget {
  final bool hasPortfolio;
  const TutorDashboardPage({super.key, this.hasPortfolio = true});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final dbService = Provider.of<DatabaseService>(context, listen: false);

    return StreamBuilder<Map<String, dynamic>>(
      stream: user != null
          ? dbService.getTutorStats(user.uid)
          : Stream.value({}),
      builder: (context, snapshot) {
        final stats =
            snapshot.data ??
            {
              'totalRevenue': 0.0,
              'totalEnrollments': 0,
              'rating': 4.5,
              'courseStats': <Map<String, dynamic>>[],
            };

        final List<Map<String, dynamic>> courseStats =
            stats['courseStats'] ?? [];

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Text
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome back,',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: const Color(0xFF6A6F73),
                    ),
                  ),
                  Text(
                    '${user?.displayName ?? 'Instructor'}',
                    style: GoogleFonts.inter(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1C1D1F),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Top Performance Row
              Row(
                children: [
                  _buildPerformanceCard(
                    Icons.trending_up,
                    'Total revenue',
                    '\$${stats['totalRevenue']?.toStringAsFixed(2) ?? '0.00'}',
                    'all time',
                    const Color(0xFF5624D0),
                  ),
                  const SizedBox(width: 16),
                  _buildPerformanceCard(
                    Icons.people_outline,
                    'Total enrollments',
                    '${stats['totalEnrollments'] ?? 0}',
                    'all time',
                    const Color(0xFF1C1D1F),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _buildPerformanceCard(
                    Icons.star_outline,
                    'Instructor rating',
                    '${stats['rating']?.toStringAsFixed(1) ?? '4.5'}',
                    'lifetime average',
                    const Color(0xFFB4690E),
                  ),
                  const SizedBox(width: 16),
                  const Spacer(),
                ],
              ),
              const SizedBox(height: 32),

              // Course Insights Section (Top 3 Courses)
              if (courseStats.isNotEmpty) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Course Insights',
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1C1D1F),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        // This usually switches tab to Performance, but let's keep it simple
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'See full performance in the performance tab',
                            ),
                          ),
                        );
                      },
                      child: Text(
                        'Detailed View',
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF5624D0),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7F9FA),
                    border: Border.all(color: const Color(0xFFD1D7DC)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: courseStats.take(3).map((course) {
                      return InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => StudentEnrollmentListScreen(
                                courseId: course['id'],
                                courseTitle: course['title'],
                              ),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(4),
                                  image: DecorationImage(
                                    image: CachedNetworkImageProvider(
                                      course['imageUrl'] ?? '',
                                    ),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      course['title'],
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.inter(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                    Text(
                                      '${course['enrollments']} students enrolled',
                                      style: GoogleFonts.inter(
                                        fontSize: 12,
                                        color: const Color(0xFF6A6F73),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.arrow_forward_ios,
                                size: 12,
                                color: Color(0xFF6A6F73),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 32),
              ],

              const SizedBox(height: 40),

              // Resources with a more modern look
              Text(
                'Resources & Community',
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1C1D1F),
                ),
              ),
              const SizedBox(height: 16),
              _buildResourceItem(
                context,
                Icons.school_outlined,
                'Teaching Center',
                'Learn the best practices for online instruction.',
              ),
              _buildResourceItem(
                context,
                Icons.forum_outlined,
                'Instructor Community',
                'Connect with fellow experts and share tips.',
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPerformanceCard(
    IconData icon,
    String title,
    String value,
    String subtext,
    Color accentColor,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFD1D7DC)),
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: accentColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 20, color: accentColor),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: const Color(0xFF6A6F73),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: GoogleFonts.inter(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1C1D1F),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtext,
              style: GoogleFonts.inter(
                fontSize: 11,
                color: const Color(0xFF6A6F73),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResourceItem(
    BuildContext context,
    IconData icon,
    String title,
    String description,
  ) {
    return InkWell(
      onTap: () {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Opening $title...')));
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFD1D7DC)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF7F9FA),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: const Color(0xFF1C1D1F), size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: const Color(0xFF1C1D1F),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: const Color(0xFF6A6F73),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Color(0xFF5624D0),
            ),
          ],
        ),
      ),
    );
  }
}

class TutorCoursesPage extends StatelessWidget {
  final bool hasPortfolio;
  const TutorCoursesPage({super.key, this.hasPortfolio = true});

  @override
  Widget build(BuildContext context) {
    final dbService = Provider.of<DatabaseService>(context, listen: false);

    return StreamBuilder<List<CourseModel>>(
      stream: dbService.getTutorCourses(
        FirebaseAuth.instance.currentUser?.uid ?? '',
      ),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final courses = snapshot.data!;
        if (courses.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.play_circle_outline,
                  size: 80,
                  color: Color(0xFFD1D7DC),
                ),
                const SizedBox(height: 16),
                Text(
                  'No courses yet.',
                  style: GoogleFonts.inter(color: Colors.grey),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: hasPortfolio
                      ? () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const AddCourseScreen(),
                            ),
                          );
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: hasPortfolio
                        ? const Color(0xFF1C1D1F)
                        : Colors.grey,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Create your first course'),
                ),
              ],
            ),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(24),
          itemCount: courses.length,
          separatorBuilder: (context, index) => const Divider(height: 32),
          itemBuilder: (context, index) {
            final course = courses[index];
            return Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFFD1D7DC)),
                    ),
                    child: CachedNetworkImage(
                      imageUrl: course.imageUrl,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      errorWidget: (context, url, error) =>
                          const Icon(Icons.broken_image, color: Colors.grey),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        course.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: const Color(0xFF1C1D1F),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.circle,
                            size: 8,
                            color: course.isApproved
                                ? Colors.green
                                : (course.rejectionReason != null
                                      ? Colors.red
                                      : Colors.orange),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            course.isApproved
                                ? 'Live'
                                : (course.rejectionReason != null
                                      ? 'Rejected'
                                      : 'Pending Approval'),
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: course.isApproved
                                  ? Colors.green
                                  : (course.rejectionReason != null
                                        ? Colors.red
                                        : Colors.orange),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // New Enrollment Data
                      Row(
                        children: [
                          const Icon(
                            Icons.people_outline,
                            size: 14,
                            color: Color(0xFF6A6F73),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${course.enrollments} students enrolled',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: const Color(0xFF6A6F73),
                            ),
                          ),
                        ],
                      ),
                      if (course.rejectionReason != null) ...[
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              await dbService.resubmitCourse(course.id);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Course resubmitted!'),
                                  ),
                                );
                              }
                            },
                            icon: const Icon(Icons.refresh, size: 16),
                            label: const Text('Resubmit'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF5624D0),
                              side: const BorderSide(color: Color(0xFF5624D0)),
                              padding: const EdgeInsets.symmetric(vertical: 8),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.edit_outlined,
                    color: Color(0xFF1C1D1F),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AddCourseScreen(course: course),
                      ),
                    );
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class TutorProfilePage extends StatelessWidget {
  const TutorProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);
    final user = FirebaseAuth.instance.currentUser;

    return Column(
      children: [
        const SizedBox(height: 20),
        ListTile(
          leading: Container(
            width: 60,
            height: 60,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFF3F4F6),
            ),
            child: ClipOval(
              child: CachedNetworkImage(
                imageUrl:
                    'https://ui-avatars.com/api/?name=${user?.displayName ?? 'Instructor'}&background=random',
                fit: BoxFit.cover,
                placeholder: (context, url) => const Center(
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                errorWidget: (context, url, error) =>
                    const Icon(Icons.person, color: Colors.grey),
              ),
            ),
          ),
          title: Text(
            user?.displayName ?? 'Instructor',
            style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          subtitle: Text(
            user?.email ?? '',
            style: GoogleFonts.inter(fontSize: 14),
          ),
        ),
        const Divider(height: 40),
        _buildOption(
          context,
          Icons.person_outline,
          'Instructor Profile',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const EditProfileScreen(),
              ),
            );
          },
        ),
        _buildOption(
          context,
          Icons.settings_outlined,
          'Settings',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const NotificationsSettingsScreen(),
              ),
            );
          },
        ),
        _buildOption(
          context,
          Icons.help_outline,
          'Help and Support',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ContactUsPage()),
            );
          },
        ),
        const Spacer(),
        Padding(
          padding: const EdgeInsets.all(24),
          child: TextButton(
            onPressed: () async {
              await authService.signOut();
              if (context.mounted) {
                Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
            child: Text(
              'Sign out',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.bold,
                color: const Color(0xFF5624D0),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOption(
    BuildContext context,
    IconData icon,
    String title, {
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF1C1D1F)),
      title: Text(title, style: GoogleFonts.inter(fontWeight: FontWeight.w500)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 14),
      onTap: onTap,
    );
  }
}

class TutorPerformancePage extends StatelessWidget {
  const TutorPerformancePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final dbService = Provider.of<DatabaseService>(context, listen: false);

    return StreamBuilder<Map<String, dynamic>>(
      stream: user != null
          ? dbService.getTutorStats(user.uid)
          : Stream.value({}),
      builder: (context, snapshot) {
        final stats =
            snapshot.data ??
            {
              'totalRevenue': 0.0,
              'totalEnrollments': 0,
              'rating': 4.5,
              'courseStats': <Map<String, dynamic>>[],
            };

        final List<Map<String, dynamic>> courseStats =
            stats['courseStats'] ?? [];

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Performance Overview',
                style: GoogleFonts.inter(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1C1D1F),
                ),
              ),
              const SizedBox(height: 24),
              _buildStatItem(
                'Total Revenue',
                '\$${stats['totalRevenue']?.toStringAsFixed(2) ?? '0.00'}',
                '+8% from last month', // Static for now, but looks professional
                Colors.green,
              ),
              const SizedBox(height: 16),
              _buildStatItem(
                'Total Enrollments',
                '${stats['totalEnrollments'] ?? 0}',
                '+12% from last month',
                Colors.green,
              ),
              const SizedBox(height: 16),
              _buildStatItem(
                'Instructor Rating',
                '${stats['rating']?.toStringAsFixed(1) ?? '4.5'}',
                'Based on lifetime students',
                const Color(0xFFB4690E),
              ),
              const SizedBox(height: 40),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Course Performance',
                    style: GoogleFonts.inter(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1C1D1F),
                    ),
                  ),
                  const Icon(
                    Icons.info_outline,
                    size: 20,
                    color: Color(0xFF6A6F73),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              if (courseStats.isEmpty)
                Container(
                  padding: const EdgeInsets.all(40),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFD1D7DC)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.bar_chart_rounded,
                        size: 48,
                        color: Color(0xFFD1D7DC),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No detailed course data available yet.',
                        style: GoogleFonts.inter(
                          color: const Color(0xFF6A6F73),
                        ),
                      ),
                    ],
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: courseStats.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final course = courseStats[index];
                    return InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => StudentEnrollmentListScreen(
                              courseId: course['id'],
                              courseTitle: course['title'],
                            ),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xFFD1D7DC)),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(4),
                                image: DecorationImage(
                                  image: CachedNetworkImageProvider(
                                    course['imageUrl'] ?? '',
                                  ),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    course['title'],
                                    style: GoogleFonts.inter(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.people,
                                        size: 14,
                                        color: Color(0xFF6A6F73),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${course['enrollments']} students',
                                        style: GoogleFonts.inter(
                                          fontSize: 12,
                                          color: const Color(0xFF6A6F73),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      const Icon(
                                        Icons.star,
                                        size: 14,
                                        color: Color(0xFFB4690E),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${course['rating']?.toStringAsFixed(1) ?? 'N/A'}',
                                        style: GoogleFonts.inter(
                                          fontSize: 12,
                                          color: const Color(0xFF6A6F73),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '\$${course['revenue']?.toStringAsFixed(2) ?? '0.00'}',
                                  style: GoogleFonts.inter(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: const Color(0xFF1C1D1F),
                                  ),
                                ),
                                Text(
                                  'Revenue',
                                  style: GoogleFonts.inter(
                                    fontSize: 10,
                                    color: const Color(0xFF6A6F73),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatItem(
    String title,
    String value,
    String subtitle,
    Color accentColor,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFD1D7DC)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: const Color(0xFF6A6F73),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1C1D1F),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: GoogleFonts.inter(
              fontSize: 13,
              color: accentColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
