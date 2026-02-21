import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/course_model.dart';
import '../services/database_service.dart';
import 'course_detail.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../widgets/shimmer_widgets.dart';
import 'package:animate_do/animate_do.dart';

class StudentSearchPage extends StatefulWidget {
  const StudentSearchPage({super.key});

  @override
  State<StudentSearchPage> createState() => _StudentSearchPageState();
}

class _StudentSearchPageState extends State<StudentSearchPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final dbService = Provider.of<DatabaseService>(context, listen: false);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 20,
        title: FadeInDown(
          child: Container(
            height: 50,
            decoration: BoxDecoration(
              color: const Color(0xFFF7F9FA),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFF1C1D1F).withOpacity(0.1),
              ),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value),
              style: GoogleFonts.inter(
                fontSize: 15,
                color: const Color(0xFF1C1D1F),
              ),
              decoration: InputDecoration(
                hintText: 'Search for courses, tutors...',
                hintStyle: GoogleFonts.inter(
                  fontSize: 14,
                  color: const Color(0xFF6A6F73),
                ),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: Color(0xFF1C1D1F),
                ),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded, size: 20),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ),
      ),
      body: _searchQuery.isEmpty
          ? _buildInitialState()
          : StreamBuilder<List<CourseModel>>(
              stream: dbService.searchCourses(_searchQuery),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: Color(0xFFA435F0)),
                  );
                }

                final results = snapshot.data ?? [];

                if (results.isEmpty) {
                  return _buildNoResults();
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: results.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 32),
                  itemBuilder: (context, index) => FadeInUp(
                    delay: Duration(milliseconds: index * 50),
                    child: _buildSearchResultItem(context, results[index]),
                  ),
                );
              },
            ),
    );
  }

  Widget _buildInitialState() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FadeInLeft(
            child: Text(
              'Browse categories',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1C1D1F),
              ),
            ),
          ),
          const SizedBox(height: 24),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 1.5,
            children: [
              _buildCategoryTile(
                'Development',
                Icons.code_rounded,
                const Color(0xFFE8F5E9),
              ),
              _buildCategoryTile(
                'Business',
                Icons.business_center_rounded,
                const Color(0xFFE3F2FD),
              ),
              _buildCategoryTile(
                'Design',
                Icons.palette_rounded,
                const Color(0xFFF3E5F5),
              ),
              _buildCategoryTile(
                'Marketing',
                Icons.trending_up_rounded,
                const Color(0xFFFFF3E0),
              ),
              _buildCategoryTile(
                'IT & Software',
                Icons.computer_rounded,
                const Color(0xFFE0F2F1),
              ),
              _buildCategoryTile(
                'Personal Development',
                Icons.psychology_rounded,
                const Color(0xFFFBE9E7),
              ),
              _buildCategoryTile(
                'Photography',
                Icons.camera_alt_rounded,
                const Color(0xFFEFEBE9),
              ),
              _buildCategoryTile(
                'Music',
                Icons.music_note_rounded,
                const Color(0xFFFAFAFA),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryTile(String title, IconData icon, Color bgColor) {
    return FadeInUp(
      child: InkWell(
        onTap: () {
          setState(() {
            _searchController.text = title;
            _searchQuery = title.toLowerCase();
          });
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFEDEFF1)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: const Color(0xFF1C1D1F), size: 28),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1C1D1F),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNoResults() {
    return Center(
      child: FadeIn(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.search_off_rounded,
                size: 80,
                color: Color(0xFFD1D7DC),
              ),
              const SizedBox(height: 24),
              Text(
                "No results for '$_searchQuery'",
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1C1D1F),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "Try searching for something else or browse categories.",
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  color: const Color(0xFF6A6F73),
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchResultItem(BuildContext context, CourseModel course) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CourseDetailPage(course: course),
          ),
        );
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFEDEFF1)),
            ),
            clipBehavior: Clip.antiAlias,
            child: CachedNetworkImage(
              imageUrl: course.imageUrl,
              fit: BoxFit.cover,
              placeholder: (context, url) => const ShimmerLoading(
                width: double.infinity,
                height: double.infinity,
              ),
              errorWidget: (context, url, error) =>
                  const Icon(Icons.school, color: Colors.grey),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  course.title,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: const Color(0xFF1C1D1F),
                    height: 1.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  course.tutorName,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: const Color(0xFF6A6F73),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '\$${course.price.toStringAsFixed(2)}',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: const Color(0xFF1C1D1F),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
