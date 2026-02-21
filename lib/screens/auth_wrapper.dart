import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import 'student_home.dart';
import 'tutor_home.dart';
import 'admin_home.dart';
import 'onboarding_screen.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);

    return StreamBuilder<User?>(
      stream: authService.user,
      initialData: FirebaseAuth.instance.currentUser,
      builder: (context, snapshot) {
        // If the stream is still connecting and we don't have initial data
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = snapshot.data;

        if (user != null) {
          // User is logged in, now fetch the role
          return FutureBuilder<String?>(
            future: authService.getUserRole(user.uid),
            builder: (context, roleSnapshot) {
              if (roleSnapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }

              final role = roleSnapshot.data;
              if (role == 'Student') {
                return const StudentHome();
              } else if (role == 'Tutor') {
                return const TutorHome();
              } else if (role == 'Admin') {
                return const AdminHome();
              } else {
                // If logged in but no role found, default to Student or show role selector
                // For now, let's try StudentHome to avoid kicking them out
                return const StudentHome();
              }
            },
          );
        }

        // User is not logged in
        return const OnboardingScreen();
      },
    );
  }
}
