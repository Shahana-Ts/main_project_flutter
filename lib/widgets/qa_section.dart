import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/qa_model.dart';
import '../services/database_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:animate_do/animate_do.dart';

class QASection extends StatefulWidget {
  final String targetId;
  final String targetType; // 'live_sessions' or 'courses'
  final String tutorId;

  const QASection({
    super.key,
    required this.targetId,
    required this.targetType,
    required this.tutorId,
  });

  @override
  State<QASection> createState() => _QASectionState();
}

class _QASectionState extends State<QASection> {
  final TextEditingController _questionController = TextEditingController();
  String _searchQuery = '';
  String _sortBy = 'Most Upvoted'; // 'Most Upvoted' or 'Newest'

  void _submitQuestion() async {
    if (_questionController.text.trim().isEmpty) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final dbService = Provider.of<DatabaseService>(context, listen: false);
    final question = QAQuestionModel(
      id: '',
      targetId: widget.targetId,
      userId: user.uid,
      userName: user.displayName ?? 'Anonymous',
      userImageUrl:
          'https://ui-avatars.com/api/?name=${user.displayName ?? "User"}&background=random',
      text: _questionController.text.trim(),
      timestamp: DateTime.now(),
    );

    await dbService.postQuestion(
      targetType: widget.targetType,
      targetId: widget.targetId,
      question: question,
    );
    _questionController.clear();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final dbService = Provider.of<DatabaseService>(context);
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    final bool isTutor = currentUserId == widget.tutorId;

    return Column(
      children: [
        // Search and Sort Header
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7F9FA),
                    border: Border.all(color: const Color(0xFFD1D7DC)),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: TextField(
                    onChanged: (value) => setState(() => _searchQuery = value),
                    decoration: InputDecoration(
                      hintText: 'Search all questions',
                      hintStyle: GoogleFonts.inter(
                        fontSize: 14,
                        color: const Color(0xFF6A6F73),
                      ),
                      prefixIcon: const Icon(
                        Icons.search,
                        size: 20,
                        color: Color(0xFF6A6F73),
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.only(top: 8),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              DropdownButton<String>(
                value: _sortBy,
                underline: const SizedBox(),
                icon: const Icon(Icons.filter_list, size: 20),
                style: GoogleFonts.inter(
                  color: const Color(0xFF1C1D1F),
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
                onChanged: (String? newValue) {
                  if (newValue != null) setState(() => _sortBy = newValue);
                },
                items: <String>['Most Upvoted', 'Newest']
                    .map<DropdownMenuItem<String>>((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    })
                    .toList(),
              ),
            ],
          ),
        ),

        // Questions List
        Expanded(
          child: StreamBuilder<List<QAQuestionModel>>(
            stream: dbService.getQuestions(
              targetType: widget.targetType,
              targetId: widget.targetId,
            ),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return _buildEmptyState();
              }

              var questions = snapshot.data!;

              // Filter
              if (_searchQuery.isNotEmpty) {
                questions = questions
                    .where(
                      (q) =>
                          q.text.toLowerCase().contains(
                            _searchQuery.toLowerCase(),
                          ) ||
                          q.userName.toLowerCase().contains(
                            _searchQuery.toLowerCase(),
                          ),
                    )
                    .toList();
              }

              // Sort
              if (_sortBy == 'Newest') {
                questions.sort((a, b) => b.timestamp.compareTo(a.timestamp));
              } else {
                questions.sort((a, b) => b.upvotes.compareTo(a.upvotes));
              }

              return ListView.separated(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 20,
                ),
                itemCount: questions.length,
                separatorBuilder: (context, index) => const Divider(height: 32),
                itemBuilder: (context, index) {
                  return FadeInUp(
                    delay: Duration(milliseconds: index * 100),
                    duration: const Duration(milliseconds: 400),
                    child: _QuestionTile(
                      question: questions[index],
                      isTutor: isTutor,
                      onUpvote: () => dbService.upvoteQuestion(
                        targetType: widget.targetType,
                        targetId: widget.targetId,
                        questionId: questions[index].id,
                      ),
                      onAnswered: () {
                        dbService.markQuestionAsAnswered(
                          targetType: widget.targetType,
                          targetId: widget.targetId,
                          questionId: questions[index].id,
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Question marked as answered'),
                          ),
                        );
                      },
                    ),
                  );
                },
              );
            },
          ),
        ),

        // Input Field (Always visible for students)
        if (!isTutor)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.grey.shade200)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  offset: const Offset(0, -2),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _questionController,
                    maxLines: null,
                    decoration: InputDecoration(
                      hintText: 'Ask a question...',
                      hintStyle: GoogleFonts.inter(color: Colors.grey),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF7F9FA),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: _submitQuestion,
                  icon: const Icon(Icons.send, color: Color(0xFF5624D0)),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: FadeIn(
        duration: const Duration(milliseconds: 600),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF5624D0).withOpacity(0.05),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.question_answer_rounded,
                size: 64,
                color: Color(0xFF5624D0),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No questions yet',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1C1D1F),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Be the first to start the conversation!',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                color: const Color(0xFF6A6F73),
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 32),
            if (FirebaseAuth.instance.currentUser?.uid != widget.tutorId)
              ElevatedButton(
                onPressed: () =>
                    FocusScope.of(context).requestFocus(FocusNode()),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5624D0),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Ask a Question',
                  style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _QuestionTile extends StatelessWidget {
  final QAQuestionModel question;
  final bool isTutor;
  final VoidCallback onUpvote;
  final VoidCallback onAnswered;

  const _QuestionTile({
    required this.question,
    required this.isTutor,
    required this.onUpvote,
    required this.onAnswered,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: const Color(0xFF5624D0).withOpacity(0.1),
          child: Text(
            question.userName.isNotEmpty
                ? question.userName[0].toUpperCase()
                : '?',
            style: const TextStyle(
              color: Color(0xFF5624D0),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    question.userName,
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: const Color(0xFF1C1D1F),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    DateFormat.yMMMd().format(question.timestamp),
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: const Color(0xFF6A6F73),
                    ),
                  ),
                  if (question.isAnswered) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFACF2D0),
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: Text(
                        'ANSWERED',
                        style: GoogleFonts.inter(
                          color: const Color(0xFF00582D),
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 4),
              Text(
                question.text,
                style: GoogleFonts.inter(
                  fontSize: 15,
                  color: const Color(0xFF1C1D1F),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  GestureDetector(
                    onTap: onUpvote,
                    child: TweenAnimationBuilder<double>(
                      duration: const Duration(milliseconds: 200),
                      tween: Tween(
                        begin: 1.0,
                        end: question.upvotes > 0 ? 1.05 : 1.0,
                      ),
                      builder: (context, scale, child) {
                        return Transform.scale(
                          scale: scale,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: question.upvotes > 0
                                    ? const Color(0xFF5624D0)
                                    : const Color(0xFFD1D7DC),
                              ),
                              borderRadius: BorderRadius.circular(4),
                              color: question.upvotes > 0
                                  ? const Color(0xFF5624D0).withOpacity(0.05)
                                  : Colors.transparent,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  question.upvotes > 0
                                      ? Icons.thumb_up
                                      : Icons.thumb_up_off_alt,
                                  size: 16,
                                  color: question.upvotes > 0
                                      ? const Color(0xFF5624D0)
                                      : const Color(0xFF6A6F73),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '${question.upvotes}',
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: question.upvotes > 0
                                        ? const Color(0xFF5624D0)
                                        : const Color(0xFF6A6F73),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  if (isTutor && !question.isAnswered) ...[
                    const SizedBox(width: 16),
                    TextButton(
                      onPressed: onAnswered,
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFF5624D0),
                        padding: EdgeInsets.zero,
                      ),
                      child: Text(
                        'Mark as answered',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
