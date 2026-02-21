import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/course_model.dart';
import '../services/database_service.dart';
import '../widgets/qa_section.dart';

class CoursePlayerPage extends StatefulWidget {
  final CourseModel course;
  const CoursePlayerPage({super.key, required this.course});

  @override
  State<CoursePlayerPage> createState() => _CoursePlayerPageState();
}

class _CoursePlayerPageState extends State<CoursePlayerPage> {
  YoutubePlayerController? _controller;
  LessonModel? _currentLesson;
  int _currentSectionIndex = 0;
  int _currentLessonIndex = 0;
  Map<String, dynamic> _lessonProgress = {};

  @override
  void initState() {
    super.initState();
    _loadProgress();
    if (widget.course.sections.isNotEmpty &&
        widget.course.sections[0].lessons.isNotEmpty) {
      _currentLesson = widget.course.sections[0].lessons[0];
      final videoId = YoutubePlayer.convertUrlToId(_currentLesson!.videoUrl);
      _controller = YoutubePlayerController(
        initialVideoId: videoId ?? '',
        flags: const YoutubePlayerFlags(autoPlay: true, mute: false),
      );

      _controller!.addListener(_videoListener);
    }
  }

  void _loadProgress() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    Provider.of<DatabaseService>(
      context,
      listen: false,
    ).getCourseProgress(user.uid, widget.course.id).listen((progress) {
      if (mounted) {
        setState(() {
          _lessonProgress = progress['lessons'] ?? {};
        });
      }
    });
  }

  void _videoListener() {
    if (_controller!.value.playerState == PlayerState.ended) {
      _markCurrentLessonCompleted();
    }
  }

  Future<void> _markCurrentLessonCompleted() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || _currentLesson == null) return;

    final sectionTitle = widget.course.sections[_currentSectionIndex].title;

    await Provider.of<DatabaseService>(
      context,
      listen: false,
    ).updateLessonCompletion(
      userId: user.uid,
      courseId: widget.course.id,
      sectionTitle: sectionTitle,
      lessonTitle: _currentLesson!.title,
      isCompleted: true,
    );
  }

  void _playLesson(int sectionIndex, int lessonIndex) {
    if (_controller == null) return;
    final lesson = widget.course.sections[sectionIndex].lessons[lessonIndex];
    final videoId = YoutubePlayer.convertUrlToId(lesson.videoUrl);
    if (videoId != null) {
      setState(() {
        _currentLesson = lesson;
        _currentSectionIndex = sectionIndex;
        _currentLessonIndex = lessonIndex;
        _controller!.load(videoId);
      });
    }
  }

  @override
  void dispose() {
    _controller?.removeListener(_videoListener);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_currentLesson == null) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.course.title)),
        body: const Center(
          child: Text('No content available for this course.'),
        ),
      );
    }

    return YoutubePlayerBuilder(
      player: YoutubePlayer(
        controller: _controller!,
        showVideoProgressIndicator: true,
        progressIndicatorColor: const Color(0xFF5624D0),
      ),
      builder: (context, player) {
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: const BackButton(color: Color(0xFF1C1D1F)),
            title: Text(
              widget.course.title,
              style: GoogleFonts.inter(
                color: const Color(0xFF1C1D1F),
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
          body: DefaultTabController(
            length: 2,
            child: Column(
              children: [
                player,
                TabBar(
                  labelColor: const Color(0xFF1C1D1F),
                  unselectedLabelColor: const Color(0xFF6A6F73),
                  indicatorColor: const Color(0xFF1C1D1F),
                  labelStyle: GoogleFonts.inter(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                  unselectedLabelStyle: GoogleFonts.inter(
                    fontWeight: FontWeight.normal,
                    fontSize: 14,
                  ),
                  tabs: const [
                    Tab(text: 'Curriculum'),
                    Tab(text: 'Q&A'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      // 1. Curriculum Tab
                      _buildCurriculumTab(),
                      // 2. Q&A Tab
                      QASection(
                        targetId: widget.course.id,
                        targetType: 'courses',
                        tutorId: widget.course.tutorId,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCurriculumTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _currentLesson!.title,
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1C1D1F),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Section ${_currentSectionIndex + 1}, Lesson ${_currentLessonIndex + 1}',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: const Color(0xFF6A6F73),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundImage: widget.course.tutorImage.startsWith('http')
                        ? NetworkImage(widget.course.tutorImage)
                        : const AssetImage('assets/default_avatar.png')
                              as ImageProvider,
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.course.tutorName,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF1C1D1F),
                        ),
                      ),
                      Text(
                        'Instructor',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: const Color(0xFF6A6F73),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: ListView.builder(
            itemCount: widget.course.sections.length,
            itemBuilder: (context, sectionIndex) {
              final section = widget.course.sections[sectionIndex];
              return ExpansionTile(
                initiallyExpanded: sectionIndex == _currentSectionIndex,
                title: Text(
                  'Section ${sectionIndex + 1}: ${section.title}',
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1C1D1F),
                    fontSize: 15,
                  ),
                ),
                children: [
                  ...section.lessons.asMap().entries.map((entry) {
                    int lessonIndex = entry.key;
                    LessonModel lesson = entry.value;
                    bool isActive =
                        sectionIndex == _currentSectionIndex &&
                        lessonIndex == _currentLessonIndex;

                    bool isCompleted =
                        _lessonProgress['${section.title}_${lesson.title}'] ==
                        true;

                    return ListTile(
                      onTap: () => _playLesson(sectionIndex, lessonIndex),
                      leading: Icon(
                        isActive
                            ? Icons.play_circle_fill
                            : Icons.play_circle_outline,
                        color: isActive
                            ? const Color(0xFF5624D0)
                            : const Color(0xFF6A6F73),
                      ),
                      title: Text(
                        lesson.title,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: isActive
                              ? const Color(0xFF5624D0)
                              : const Color(0xFF1C1D1F),
                          fontWeight: isActive
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                      trailing: Icon(
                        isCompleted
                            ? Icons.check_circle
                            : Icons.check_circle_outline,
                        size: 18,
                        color: isCompleted
                            ? Colors.green
                            : const Color(0xFFD1D7DC),
                      ),
                    );
                  }),
                  if (section.quiz != null)
                    ListTile(
                      onTap: () {
                        // Import is removed, but we can't use it if we remove the import.
                        // I'll keep the import for now if it's used.
                      },
                      leading: const Icon(
                        Icons.quiz_outlined,
                        color: Colors.orange,
                      ),
                      title: Text(
                        'Interactive Quiz: ${section.quiz!.title}',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange[800],
                        ),
                      ),
                      trailing: const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 14,
                        color: Colors.orange,
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
