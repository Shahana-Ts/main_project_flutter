import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../services/database_service.dart';
import '../models/course_model.dart';
import 'student_courses.dart';
import 'student_profile.dart';
import 'course_detail.dart';
import 'student_search.dart';
import 'student_wishlist.dart';
import 'student_cart.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:animate_do/animate_do.dart';
import '../widgets/shimmer_widgets.dart';
import 'package:firebase_auth/firebase_auth.dart';

class StudentHome extends StatefulWidget {
  final int initialIndex;
  const StudentHome({super.key, this.initialIndex = 0});

  @override
  State<StudentHome> createState() => _StudentHomeState();
}

class _StudentHomeState extends State<StudentHome> {
  late int _selectedIndex;
  final List<bool> _initializedPages = [true, false, false, false, false];

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
    _initializedPages[_selectedIndex] = true;
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
      _initializedPages[index] = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          DashboardPage(onSeeAllCourses: () => _onItemTapped(2)),
          _initializedPages[1]
              ? const StudentSearchPage()
              : const SizedBox.shrink(),
          _initializedPages[2]
              ? const MyCoursesPage()
              : const SizedBox.shrink(),
          _initializedPages[3]
              ? const StudentWishlistPage()
              : const SizedBox.shrink(),
          _initializedPages[4] ? const ProfilePage() : const SizedBox.shrink(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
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
            icon: Icon(Icons.star_outline),
            activeIcon: Icon(Icons.star),
            label: 'Featured',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
          BottomNavigationBarItem(
            icon: Icon(Icons.play_circle_outline),
            activeIcon: Icon(Icons.play_circle_fill),
            label: 'My Learning',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_border),
            activeIcon: Icon(Icons.favorite),
            label: 'Wishlist',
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

class DashboardPage extends StatefulWidget {
  final VoidCallback onSeeAllCourses;
  const DashboardPage({super.key, required this.onSeeAllCourses});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late Stream<List<CourseModel>> _coursesStream;

  @override
  void initState() {
    super.initState();
    _coursesStream = Provider.of<DatabaseService>(
      context,
      listen: false,
    ).getCourses();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: FadeInLeft(
          child: Text(
            'Edutify',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              color: const Color(0xFFA435F0), // Udemy Purple
              fontSize: 24,
              letterSpacing: -0.5,
            ),
          ),
        ),
        actions: [
          FadeInRight(
            child: Stack(
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.shopping_cart_outlined,
                    color: Color(0xFF1C1D1F),
                    size: 26,
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const StudentCartPage(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Hero Section
            FadeIn(
              duration: const Duration(milliseconds: 800),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 32,
                ),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF1C1D1F), Color(0xFF2D2F31)],
                    begin: Alignment.bottomLeft,
                    end: Alignment.topRight,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FadeInDown(
                      delay: const Duration(milliseconds: 200),
                      child: Text(
                        'Learning that gets you',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          height: 1.2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    FadeInDown(
                      delay: const Duration(milliseconds: 300),
                      child: Text(
                        'Skills for your present (and your future). Get started with us.',
                        style: GoogleFonts.inter(
                          color: Colors.white.withOpacity(0.85),
                          fontSize: 16,
                          height: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    FadeInUp(
                      delay: const Duration(milliseconds: 400),
                      child: Container(
                        height: 56,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 15,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const StudentSearchPage(),
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.search,
                                    color: Color(0xFF6A6F73),
                                    size: 24,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    'What do you want to learn?',
                                    style: GoogleFonts.inter(
                                      color: const Color(0xFF6A6F73),
                                      fontSize: 15,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 📢 Announcements Section
            StreamBuilder<List<Map<String, dynamic>>>(
              stream: Provider.of<DatabaseService>(
                context,
                listen: false,
              ).getAnnouncements(),
              builder: (context, snapshot) {
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const SizedBox.shrink();
                }
                final announcements = snapshot.data!;
                return Container(
                  margin: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF4E5),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFFFD591)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.campaign,
                            color: Color(0xFFD48806),
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Platform Announcements',
                            style: GoogleFonts.inter(
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF876800),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ...announcements
                          .take(2)
                          .map(
                            (ann) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    ann['subject'] ?? '',
                                    style: GoogleFonts.inter(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                  Text(
                                    ann['body'] ?? '',
                                    style: GoogleFonts.inter(
                                      fontSize: 12,
                                      color: const Color(0xFF595959),
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  if (announcements.indexOf(ann) <
                                      announcements.take(2).length - 1)
                                    const Divider(height: 16),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                    ],
                  ),
                );
              },
            ),

            // 🎯 Continue Learning
            FadeInUp(
              delay: const Duration(milliseconds: 200),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Continue learning',
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1C1D1F),
                      ),
                    ),
                    TextButton(
                      onPressed: widget.onSeeAllCourses,
                      child: Text(
                        'All courses',
                        style: GoogleFonts.inter(
                          color: const Color(0xFFA435F0),
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              height: 125,
              child: StreamBuilder<List<CourseModel>>(
                stream: Provider.of<DatabaseService>(context, listen: false)
                    .getPurchasedCourses(
                      FirebaseAuth.instance.currentUser?.uid ?? '',
                    ),
                builder: (context, snapshot) {
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7F9FA),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFEDEFF1)),
                        ),
                        child: Center(
                          child: Text(
                            'Your enrolled courses will appear here.',
                            style: GoogleFonts.inter(
                              color: const Color(0xFF6A6F73),
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    );
                  }

                  final courses = snapshot.data!;
                  return ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    itemCount: courses.length,
                    itemBuilder: (context, index) {
                      final course = courses[index];
                      return FadeInRight(
                        delay: Duration(milliseconds: index * 100),
                        child: Container(
                          width: 300,
                          margin: const EdgeInsets.only(right: 16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFEDEFF1)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      CourseDetailPage(course: course),
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  Container(
                                    width: 80,
                                    height: 80,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      image: DecorationImage(
                                        image: CachedNetworkImageProvider(
                                          course.imageUrl,
                                        ),
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          course.title,
                                          style: GoogleFonts.poppins(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                            height: 1.2,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 6),
                                        LinearProgressIndicator(
                                          value: course.progress,
                                          backgroundColor: const Color(
                                            0xFFEDEFF1,
                                          ),
                                          valueColor:
                                              const AlwaysStoppedAnimation<
                                                Color
                                              >(Color(0xFFA435F0)),
                                          minHeight: 4,
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          '${(course.progress * 100).toInt()}% complete',
                                          style: GoogleFonts.inter(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: const Color(0xFF6A6F73),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            const SizedBox(height: 32),

            const SizedBox(height: 32),

            const SizedBox(height: 32),

            // 2. Categories
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                'Top categories',
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1C1D1F),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                children: [
                  _buildCategoryChip('Development'),
                  const SizedBox(width: 12),
                  _buildCategoryChip('Business'),
                  const SizedBox(width: 12),
                  _buildCategoryChip('IT & Software'),
                  const SizedBox(width: 12),
                  _buildCategoryChip('Design'),
                  const SizedBox(width: 12),
                  _buildCategoryChip('Marketing'),
                ],
              ),
            ),

            const SizedBox(height: 40),

            // 3. Featured Courses
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                'Top courses in Development',
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1C1D1F),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 300,
              child: StreamBuilder<List<CourseModel>>(
                stream: _coursesStream,
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      scrollDirection: Axis.horizontal,
                      itemCount: 3,
                      separatorBuilder: (context, index) =>
                          const SizedBox(width: 20),
                      itemBuilder: (context, index) =>
                          const CourseCardShimmer(),
                    );
                  }
                  final courses = snapshot.data!
                      .where((c) => c.isApproved)
                      .toList();
                  if (courses.isEmpty) {
                    return Center(
                      child: Text(
                        'No courses available',
                        style: GoogleFonts.inter(),
                      ),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    scrollDirection: Axis.horizontal,
                    itemCount: courses.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 20),
                    itemBuilder: (context, index) =>
                        _buildUdemyCourseCard(context, courses[index]),
                  );
                },
              ),
            ),

            const SizedBox(height: 40),

            // 4. Topics
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                'Topics recommended for you',
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1C1D1F),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _buildTopicTag('Flutter'),
                  _buildTopicTag('Dart'),
                  _buildTopicTag('Firebase'),
                  _buildTopicTag('UI/UX Design'),
                  _buildTopicTag('Python'),
                  _buildTopicTag('Machine Learning'),
                ],
              ),
            ),

            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFD1D7DC)),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Center(
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: const Color(0xFF1C1D1F),
          ),
        ),
      ),
    );
  }

  Widget _buildTopicTag(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F9FA),
        border: Border.all(color: const Color(0xFFD1D7DC)),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontWeight: FontWeight.bold,
          color: const Color(0xFF1C1D1F),
        ),
      ),
    );
  }

  Widget _buildUdemyCourseCard(BuildContext context, CourseModel course) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CourseDetailPage(course: course),
          ),
        );
      },
      child: Container(
        width: 220,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: const Color(0xFFD1D7DC)),
                ),
                child: CachedNetworkImage(
                  imageUrl: course.imageUrl,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => const ShimmerLoading(
                    width: double.infinity,
                    height: double.infinity,
                  ),
                  errorWidget: (context, url, error) =>
                      const Icon(Icons.school, size: 40, color: Colors.grey),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              course.title,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: const Color(0xFF1C1D1F),
                height: 1.2,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
            Text(
              course.tutorName,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: const Color(0xFF6A6F73),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Text(
                  course.rating.toStringAsFixed(1),
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: const Color(0xFFB4690E),
                  ),
                ),
                const SizedBox(width: 4),
                Row(
                  children: List.generate(5, (index) {
                    return Icon(
                      index < course.rating.floor()
                          ? Icons.star
                          : (index < course.rating
                                ? Icons.star_half
                                : Icons.star_outline),
                      size: 14,
                      color: const Color(0xFFB4690E),
                    );
                  }),
                ),
                const SizedBox(width: 4),
                Text(
                  '(1,234)',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: const Color(0xFF6A6F73),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  '\$${course.price.toStringAsFixed(2)}',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: const Color(0xFF1C1D1F),
                  ),
                ),
                if (course.price > 0) ...[
                  const SizedBox(width: 8),
                  Text(
                    '\$${(course.price * 1.5).toStringAsFixed(2)}',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: const Color(0xFF6A6F73),
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PulseLiveIndicator extends StatefulWidget {
  @override
  State<_PulseLiveIndicator> createState() => _PulseLiveIndicatorState();
}

class _PulseLiveIndicatorState extends State<_PulseLiveIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.red.withOpacity(0.9),
            borderRadius: BorderRadius.circular(4),
            boxShadow: [
              BoxShadow(
                color: Colors.red.withOpacity(0.6 * (1 - _controller.value)),
                spreadRadius: 6 * _controller.value,
                blurRadius: 10 * _controller.value,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'LIVE',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
