import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/course_model.dart';
import '../services/database_service.dart';
import 'course_detail.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../widgets/shimmer_widgets.dart';
import 'package:animate_do/animate_do.dart';

class StudentWishlistPage extends StatefulWidget {
  const StudentWishlistPage({super.key});

  @override
  State<StudentWishlistPage> createState() => _StudentWishlistPageState();
}

class _StudentWishlistPageState extends State<StudentWishlistPage> {
  late Stream<List<CourseModel>> _wishlistStream;

  @override
  void initState() {
    super.initState();
    _wishlistStream = Provider.of<DatabaseService>(
      context,
      listen: false,
    ).getWishlist(FirebaseAuth.instance.currentUser?.uid ?? '');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        centerTitle: false,
        title: FadeInLeft(
          child: Text(
            'Wishlist',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1C1D1F),
              fontSize: 24,
            ),
          ),
        ),
      ),
      body: StreamBuilder<List<CourseModel>>(
        stream: _wishlistStream,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFFA435F0)),
            );
          }

          final wishlist = snapshot.data!;

          if (wishlist.isEmpty) {
            return _buildEmptyWishlist();
          }

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: wishlist.length,
            separatorBuilder: (context, index) => const Divider(height: 48),
            itemBuilder: (context, index) => FadeInUp(
              delay: Duration(milliseconds: index * 100),
              child: _buildWishlistItem(context, wishlist[index]),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyWishlist() {
    return Center(
      child: FadeIn(
        duration: const Duration(milliseconds: 600),
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7F9FA),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.favorite_border_rounded,
                  size: 80,
                  color: Color(0xFFD1D7DC),
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'Your wishlist is crying',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1C1D1F),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'It looks like you haven\'t found anything to love yet. Explore our featured courses and save them for later!',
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
                  // Navigate back to Featured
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
                  'Explore Courses',
                  style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWishlistItem(BuildContext context, CourseModel course) {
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
        color: Colors.transparent, // Ensures the entire row is tappable
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 100,
              height: 100,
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
                      fontSize: 15,
                      color: const Color(0xFF1C1D1F),
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    course.tutorName,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: const Color(0xFF6A6F73),
                    ),
                  ),
                  const SizedBox(height: 8),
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
                      Icon(
                        Icons.star,
                        size: 14,
                        color: const Color(0xFFB4690E),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '(${course.reviews})',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: const Color(0xFF6A6F73),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '\$${course.price.toStringAsFixed(2)}',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: const Color(0xFF1C1D1F),
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          // Remove from wishlist logic (optional for this UI upgrade)
                        },
                        child: Text(
                          'Remove',
                          style: GoogleFonts.inter(
                            color: const Color(0xFFA435F0),
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
