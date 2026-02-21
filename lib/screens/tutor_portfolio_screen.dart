import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/database_service.dart';

class TutorPortfolioScreen extends StatefulWidget {
  const TutorPortfolioScreen({super.key});

  @override
  State<TutorPortfolioScreen> createState() => _TutorPortfolioScreenState();
}

class _TutorPortfolioScreenState extends State<TutorPortfolioScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _qualificationController = TextEditingController();
  final _photoUrlController = TextEditingController();
  final _bioController = TextEditingController();
  final _specializationController = TextEditingController();
  final _experienceController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      _nameController.text = user.displayName ?? '';
      _photoUrlController.text = user.photoURL ?? '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _qualificationController.dispose();
    _photoUrlController.dispose();
    _bioController.dispose();
    _specializationController.dispose();
    _experienceController.dispose();
    super.dispose();
  }

  Future<void> _submitPortfolio() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final dbService = Provider.of<DatabaseService>(context, listen: false);
      final user = FirebaseAuth.instance.currentUser;

      if (user != null) {
        await dbService.updateUserPortfolio(user.uid, {
          'fullName': _nameController.text,
          'qualification': _qualificationController.text,
          'profileImageUrl': _photoUrlController.text,
          'bio': _bioController.text,
          'specialization': _specializationController.text,
          'experience': _experienceController.text,
        });

        // Also update the firebase auth display name and photo if changed
        await user.updateDisplayName(_nameController.text);
        if (_photoUrlController.text.isNotEmpty) {
          await user.updatePhotoURL(_photoUrlController.text);
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Portfolio created successfully!')),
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
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1C1D1F)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Create Your Portfolio',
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
                'Tell students more about you',
                style: GoogleFonts.inter(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1C1D1F),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Complete your profile to start creating courses.',
                style: GoogleFonts.inter(
                  color: const Color(0xFF6A6F73),
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 32),

              _buildLabel('Full Name'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nameController,
                decoration: _inputDecoration('e.g. Dr. Jane Smith'),
                validator: (v) => v!.isEmpty ? 'Please enter your name' : null,
              ),
              const SizedBox(height: 24),

              _buildLabel('Professional Photo URL'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _photoUrlController,
                decoration: _inputDecoration('https://example.com/photo.jpg'),
                validator: (v) =>
                    v!.isEmpty ? 'Please enter a photo URL' : null,
              ),
              const SizedBox(height: 24),

              _buildLabel('Qualification'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _qualificationController,
                decoration: _inputDecoration(
                  'e.g. PhD in Computer Science, MSc in Education',
                ),
                validator: (v) =>
                    v!.isEmpty ? 'Please enter your qualification' : null,
              ),
              const SizedBox(height: 24),

              _buildLabel('Specialization'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _specializationController,
                decoration: _inputDecoration(
                  'e.g. Flutter Development, UI Architecture',
                ),
                validator: (v) =>
                    v!.isEmpty ? 'Please enter your specialization' : null,
              ),
              const SizedBox(height: 24),

              _buildLabel('Professional Bio'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _bioController,
                maxLines: 4,
                decoration: _inputDecoration(
                  'Tell students about your background and teaching style...',
                ),
                validator: (v) => v!.isEmpty ? 'Please enter your bio' : null,
              ),
              const SizedBox(height: 24),

              _buildLabel('Experience'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _experienceController,
                maxLines: 3,
                decoration: _inputDecoration(
                  'e.g. 5 years at Tech Corp, Led 10+ mobile projects',
                ),
                validator: (v) =>
                    v!.isEmpty ? 'Please enter your experience' : null,
              ),
              const SizedBox(height: 48),

              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitPortfolio,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1C1D1F),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          'Save Portfolio',
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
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
        fontSize: 16,
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.inter(
        color: const Color(0xFF6A6F73),
        fontSize: 14,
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
