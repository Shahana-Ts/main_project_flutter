import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/database_service.dart';

class StudentEnrollmentListScreen extends StatelessWidget {
  final String courseId;
  final String courseTitle;

  const StudentEnrollmentListScreen({
    super.key,
    required this.courseId,
    required this.courseTitle,
  });

  @override
  Widget build(BuildContext context) {
    final dbService = Provider.of<DatabaseService>(context, listen: false);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Enrolled Students',
          style: GoogleFonts.inter(
            fontWeight: FontWeight.bold,
            color: const Color(0xFF1C1D1F),
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF1C1D1F)),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  courseTitle,
                  style: GoogleFonts.inter(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1C1D1F),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'List of students who purchased this course',
                  style: GoogleFonts.inter(
                    color: const Color(0xFF6A6F73),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: dbService.getCourseEnrollments(courseId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                final enrollments = snapshot.data ?? [];

                if (enrollments.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.people_outline,
                          size: 64,
                          color: Color(0xFFD1D7DC),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No students enrolled yet.',
                          style: GoogleFonts.inter(
                            color: const Color(0xFF6A6F73),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.separated(
                  itemCount: enrollments.length,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  separatorBuilder: (context, index) =>
                      const Divider(indent: 80),
                  itemBuilder: (context, index) {
                    final enrollment = enrollments[index];
                    final String name = enrollment['userName'] ?? 'Anonymous';
                    final String email = enrollment['userEmail'] ?? '';
                    final String imageUrl = enrollment['userImageUrl'] ?? '';
                    final dynamic purchaseDateRaw = enrollment['purchaseDate'];

                    String formattedDate = 'Recently';
                    if (purchaseDateRaw != null) {
                      try {
                        if (purchaseDateRaw is Timestamp) {
                          formattedDate = DateFormat(
                            'MMM dd, yyyy',
                          ).format(purchaseDateRaw.toDate());
                        } else if (purchaseDateRaw is DateTime) {
                          formattedDate = DateFormat(
                            'MMM dd, yyyy',
                          ).format(purchaseDateRaw);
                        }
                      } catch (e) {
                        formattedDate = 'Recently';
                      }
                    }

                    final double progress = (enrollment['progress'] ?? 0.0)
                        .toDouble();
                    final double pricePaid = (enrollment['pricePaid'] ?? 0.0)
                        .toDouble();

                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      leading: CircleAvatar(
                        radius: 28,
                        backgroundColor: const Color(0xFFF7F9FA),
                        backgroundImage: imageUrl.isNotEmpty
                            ? CachedNetworkImageProvider(imageUrl)
                            : null,
                        child: imageUrl.isEmpty
                            ? const Icon(Icons.person, color: Color(0xFFD1D7DC))
                            : null,
                      ),
                      title: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              name,
                              style: GoogleFonts.inter(
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF1C1D1F),
                              ),
                            ),
                          ),
                          Text(
                            '\$${pricePaid.toStringAsFixed(2)}',
                            style: GoogleFonts.inter(
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF2D8643),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(
                            email,
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              color: const Color(0xFF6A6F73),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: progress,
                                    backgroundColor: const Color(0xFFD1D7DC),
                                    valueColor:
                                        const AlwaysStoppedAnimation<Color>(
                                          Color(0xFF5624D0),
                                        ),
                                    minHeight: 6,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                '${(progress * 100).toInt()}% complete',
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  color: const Color(0xFF1C1D1F),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Enrolled on $formattedDate',
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              color: const Color(0xFF6A6F73),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
