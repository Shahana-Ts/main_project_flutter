import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:provider/provider.dart';
import 'services/auth_service.dart';
import 'services/database_service.dart';
import 'firebase_options.dart';

import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await FirebaseAppCheck.instance.activate(
      androidProvider: AndroidProvider.debug,
      appleProvider: AppleProvider.debug,
    );
  } catch (e) {
    debugPrint("Firebase initialization failed: $e");
    // If you haven't configured Firebase yet, this might fail.
    // Use 'flutterfire configure' to set up your project.
  }
  runApp(
    MultiProvider(
      providers: [
        Provider<AuthService>(create: (_) => AuthService()),
        Provider<DatabaseService>(create: (_) => DatabaseService()),
      ],
      child: const SmartLearningApp(),
    ),
  );
}

class SmartLearningApp extends StatelessWidget {
  const SmartLearningApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Learning & Tutor Booking',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,

        // 🌈 Udemy-style color scheme
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF5624D0), // Udemy Purple
          primary: const Color(0xFF5624D0),
          secondary: const Color(0xFF1C1D1F), // Slate Black
          surface: Colors.white,
          background: Colors.white,
          error: const Color(0xFFB3261E),
        ),

        scaffoldBackgroundColor: Colors.white,

        // 🔠 Professional Typography (Inter/Roboto feel)
        textTheme: GoogleFonts.interTextTheme(Theme.of(context).textTheme)
            .copyWith(
              displayLarge: GoogleFonts.poppins(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1C1D1F),
              ),
              displayMedium: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1C1D1F),
              ),
              titleLarge: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1C1D1F),
              ),
              bodyLarge: GoogleFonts.inter(
                fontSize: 16,
                color: const Color(0xFF1C1D1F),
              ),
              bodyMedium: GoogleFonts.inter(
                fontSize: 14,
                color: const Color(0xFF1C1D1F),
              ),
            ),

        // 🔘 Premium Button style
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFA435F0), // Udemy Bright Purple
            foregroundColor: Colors.white,
            elevation: 0,
            minimumSize: const Size(double.infinity, 52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(
                0,
              ), // Udemy uses more squared buttons
            ),
            textStyle: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        // ✏ Focused Input field style
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(0),
            borderSide: const BorderSide(color: Color(0xFF6A6F73), width: 1),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(0),
            borderSide: const BorderSide(color: Color(0xFF1C1D1F), width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(0),
            borderSide: const BorderSide(color: Color(0xFF1C1D1F), width: 2),
          ),
          labelStyle: const TextStyle(
            color: Color(0xFF1C1D1F),
            fontWeight: FontWeight.bold,
          ),
          hintStyle: GoogleFonts.inter(
            color: const Color(0xFF6A6F73),
            fontSize: 14,
          ),
        ),

        // 📍 Bottom navigation bar
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Colors.white,
          selectedItemColor: Color(0xFF4A6CF7),
          unselectedItemColor: Color(0xFFAAB0B7),
          selectedLabelStyle: TextStyle(fontWeight: FontWeight.w600),
          type: BottomNavigationBarType.fixed,
          elevation: 0,
        ),
      ),

      // Start with the Splash Screen (Loading Page)
      home: const SplashScreen(),
    );
  }
}
