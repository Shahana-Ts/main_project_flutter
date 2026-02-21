import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/course_model.dart';
import '../services/database_service.dart';

class AddCourseScreen extends StatefulWidget {
  final CourseModel? course;
  const AddCourseScreen({super.key, this.course});

  @override
  State<AddCourseScreen> createState() => _AddCourseScreenState();
}

class _AddCourseScreenState extends State<AddCourseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _subtitleController = TextEditingController();
  final _priceController = TextEditingController();
  final _imageUrlController = TextEditingController();
  final _durationController = TextEditingController();
  bool _isLoading = false;
  List<SectionModel> _sections = [];

  @override
  void initState() {
    super.initState();
    if (widget.course != null) {
      _titleController.text = widget.course!.title;
      _subtitleController.text = widget.course!.subtitle;
      _priceController.text = widget.course!.price.toString();
      _imageUrlController.text = widget.course!.imageUrl;
      _durationController.text = widget.course!.duration;
      // Use toList() to create a mutable copy of the sections and lessons
      _sections = widget.course!.sections.map((s) {
        return SectionModel(
          title: s.title,
          lessons: s.lessons
              .map(
                (l) => LessonModel(
                  title: l.title,
                  videoUrl: l.videoUrl,
                  isCompleted: l.isCompleted,
                ),
              )
              .toList(),
        );
      }).toList();
    }
  }

  void _addSection() {
    setState(() {
      _sections.add(SectionModel(title: '', lessons: []));
    });
  }

  void _removeSection(int index) {
    setState(() {
      _sections.removeAt(index);
    });
  }

  void _addLesson(int sectionIndex) {
    setState(() {
      _sections[sectionIndex].lessons.add(LessonModel(title: '', videoUrl: ''));
    });
  }

  void _removeLesson(int sectionIndex, int lessonIndex) {
    setState(() {
      _sections[sectionIndex].lessons.removeAt(lessonIndex);
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _subtitleController.dispose();
    _priceController.dispose();
    _imageUrlController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  Future<void> _saveCourse() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final dbService = Provider.of<DatabaseService>(context, listen: false);
      final user = FirebaseAuth.instance.currentUser;

      if (user != null) {
        final courseData = CourseModel(
          id: widget.course?.id ?? '',
          title: _titleController.text,
          subtitle: _subtitleController.text,
          imageUrl: _imageUrlController.text,
          tutorId: user.uid,
          tutorName: user.displayName ?? 'Instructor',
          tutorImage:
              user.photoURL ??
              'https://ui-avatars.com/api/?name=${user.displayName ?? 'Instructor'}&background=random',
          price: double.parse(_priceController.text),
          duration: _durationController.text,
          progress: widget.course?.progress ?? 0.0,
          rating: widget.course?.rating ?? 0.0,
          reviews: widget.course?.reviews ?? 0,
          color: widget.course?.color ?? 0xFF5624D0,
          isApproved: widget.course?.isApproved ?? false,
          sections: _sections,
        );

        if (widget.course != null) {
          await dbService.updateCourse(courseData);
        } else {
          await dbService.addCourse(courseData);
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                widget.course != null
                    ? 'Course updated successfully!'
                    : 'Course submitted for approval!',
              ),
            ),
          );
          Navigator.pop(context);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const BackButton(color: Color(0xFF1C1D1F)),
        title: Text(
          widget.course != null ? 'Edit Course' : 'Create New Course',
          style: GoogleFonts.inter(
            fontWeight: FontWeight.bold,
            color: const Color(0xFF1C1D1F),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Course Basics',
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),

              _buildLabel('Course Title'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                decoration: _inputDecoration(
                  'e.g. Complete Flutter Bootcamp 2024',
                ),
                validator: (v) => v!.isEmpty ? 'Please enter a title' : null,
              ),
              const SizedBox(height: 20),

              _buildLabel('Subtitle (Short Description)'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _subtitleController,
                decoration: _inputDecoration(
                  'e.g. Master mobile app development from scratch',
                ),
                validator: (v) => v!.isEmpty ? 'Please enter a subtitle' : null,
              ),
              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('Price (\$)'),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _priceController,
                          keyboardType: TextInputType.number,
                          decoration: _inputDecoration('e.g. 49.99'),
                          validator: (v) => v!.isEmpty ? 'Required' : null,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('Duration'),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _durationController,
                          decoration: _inputDecoration('e.g. 24.5 hours'),
                          validator: (v) => v!.isEmpty ? 'Required' : null,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              _buildLabel('Course Cover Image URL'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _imageUrlController,
                decoration: _inputDecoration(
                  'https://example.com/course-image.jpg',
                ),
                validator: (v) =>
                    v!.isEmpty ? 'Please enter an image URL' : null,
              ),
              const SizedBox(height: 40),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Curriculum',
                    style: GoogleFonts.inter(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _addSection,
                    icon: const Icon(Icons.add, color: Color(0xFF5624D0)),
                    label: Text(
                      'Add Section',
                      style: GoogleFonts.inter(color: const Color(0xFF5624D0)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              ..._sections.asMap().entries.map((entry) {
                int sectionIndex = entry.key;
                SectionModel section = entry.value;

                return Container(
                  margin: const EdgeInsets.only(bottom: 24),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7F9FA),
                    border: Border.all(color: const Color(0xFFD1D7DC)),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              initialValue: section.title,
                              onChanged: (v) {
                                _sections[sectionIndex] = SectionModel(
                                  title: v,
                                  lessons: section.lessons,
                                );
                              },
                              decoration: _inputDecoration('Section Title'),
                              validator: (v) => v!.isEmpty ? 'Required' : null,
                            ),
                          ),
                          IconButton(
                            onPressed: () => _removeSection(sectionIndex),
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ...section.lessons.asMap().entries.map((lessonEntry) {
                        int lessonIndex = lessonEntry.key;
                        LessonModel lesson = lessonEntry.value;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      initialValue: lesson.title,
                                      onChanged: (v) {
                                        section.lessons[lessonIndex] =
                                            LessonModel(
                                              title: v,
                                              videoUrl: lesson.videoUrl,
                                            );
                                      },
                                      decoration: _inputDecoration(
                                        'Lesson Title',
                                      ),
                                      validator: (v) =>
                                          v!.isEmpty ? 'Required' : null,
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () => _removeLesson(
                                      sectionIndex,
                                      lessonIndex,
                                    ),
                                    icon: const Icon(
                                      Icons.remove_circle_outline,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                initialValue: lesson.videoUrl,
                                onChanged: (v) {
                                  section.lessons[lessonIndex] = LessonModel(
                                    title: lesson.title,
                                    videoUrl: v,
                                  );
                                },
                                decoration: _inputDecoration(
                                  'YouTube Video URL',
                                ),
                                validator: (v) =>
                                    v!.isEmpty ? 'Required' : null,
                              ),
                            ],
                          ),
                        );
                      }),
                      TextButton.icon(
                        onPressed: () => _addLesson(sectionIndex),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Add Lesson'),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveCourse,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF5624D0),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          widget.course != null
                              ? 'Update Course'
                              : 'Submit Course for Approval',
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Text(
      label,
      style: GoogleFonts.inter(
        fontWeight: FontWeight.bold,
        color: const Color(0xFF1C1D1F),
        fontSize: 15,
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.inter(
        color: const Color(0xFF6A6F73),
        fontSize: 13,
      ),
      filled: true,
      fillColor: const Color(0xFFF7F9FA),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: Color(0xFFD1D7DC)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: Color(0xFFD1D7DC)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: Color(0xFF1C1D1F), width: 2),
      ),
    );
  }
}
