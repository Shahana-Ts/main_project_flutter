import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // Stream of User
  Stream<User?> get user {
    return _auth.authStateChanges();
  }

  // Google Sign In
  Future<UserCredential?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null;

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential = await _auth.signInWithCredential(
        credential,
      );
      final User? user = userCredential.user;

      if (user != null) {
        // Check if user exists in Firestore
        final doc = await _db.collection('users').doc(user.uid).get();
        if (!doc.exists) {
          // New user from Google, create profile with default role
          await _db.collection('users').doc(user.uid).set({
            'uid': user.uid,
            'email': user.email,
            'fullName': user.displayName ?? 'Google User',
            'role': 'Student', // Default role for Google users
            'createdAt': FieldValue.serverTimestamp(),
          });
        }
      }

      return userCredential;
    } catch (e) {
      debugPrint("Google Sign-In error: $e");
      rethrow;
    }
  }

  // Sign in with email and password
  Future<UserCredential?> signIn(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      debugPrint("Login error: $e");
      rethrow;
    }
  }

  // Register with email and password and store role
  Future<UserCredential?> register({
    required String email,
    required String password,
    required String fullName,
    required String role, // 'Student', 'Tutor', 'Admin'
  }) async {
    try {
      debugPrint("Starting Auth registration for: $email");
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? user = result.user;
      debugPrint("Auth registration successful: ${user?.uid}");

      if (user != null) {
        debugPrint("Starting Firestore profile creation for: ${user.uid}");
        // Store user details in Firestore
        await _db
            .collection('users')
            .doc(user.uid)
            .set({
              'uid': user.uid,
              'email': email,
              'fullName': fullName,
              'role': role,
              'createdAt': FieldValue.serverTimestamp(),
            })
            .timeout(
              const Duration(seconds: 10),
              onTimeout: () {
                debugPrint("Firestore write timed out!");
                throw Exception(
                  "Database connection timed out. Please check your internet or Firestore rules.",
                );
              },
            );
        debugPrint("Firestore profile created successfully.");
      }

      return result;
    } catch (e) {
      debugPrint("Full Registration error: $e");
      rethrow;
    }
  }

  // Get user role from Firestore
  Future<String?> getUserRole(String uid) async {
    try {
      DocumentSnapshot doc = await _db.collection('users').doc(uid).get();
      if (doc.exists) {
        return (doc.data() as Map<String, dynamic>)['role'];
      }
      return null;
    } catch (e) {
      debugPrint("Get role error: $e");
      return null;
    }
  }

  // Get full user data from Firestore
  Future<UserModel?> getUserData(String uid) async {
    try {
      DocumentSnapshot doc = await _db.collection('users').doc(uid).get();
      if (doc.exists) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      debugPrint("Get user data error: $e");
      return null;
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Preset Admin Login
  Future<UserCredential?> loginAsPresetAdmin() async {
    const email = 'qlearn_admin@system.com'; // Using a fresh, unique email
    const password = 'password123';

    try {
      debugPrint("Attempting fresh preset admin login...");
      return await signIn(email, password);
    } on FirebaseAuthException catch (e) {
      debugPrint("Preset login failed code: ${e.code}");

      // If Email/Password is NOT enabled in Firebase Console,
      // it might return 'operation-not-allowed' or generic errors depending on platform.
      if (e.code == 'operation-not-allowed') {
        throw Exception(
          "Email/Password login is NOT enabled in your Firebase Console. Please go to Authentication -> Sign-in Method and enable 'Email/Password'.",
        );
      }

      if (e.code == 'user-not-found' ||
          e.code == 'invalid-credential' ||
          e.code == 'wrong-password' ||
          e.code == 'invalid-email') {
        try {
          debugPrint("Attempting to register fresh preset admin...");
          return await register(
            email: email,
            password: password,
            fullName: 'System Administrator',
            role: 'Admin',
          );
        } on FirebaseAuthException catch (regE) {
          if (regE.code == 'operation-not-allowed') {
            throw Exception(
              "Registration failed: Email/Password login is NOT enabled in your Firebase Console.",
            );
          }
          if (regE.code == 'email-already-in-use') {
            // If we get here, it means we can't sign in but it exists.
            // This usually means the password in DB is DIFFERENT from 'password123'.
            throw Exception(
              "A preset admin account already exists with a different password. Please delete 'qlearn_admin@system.com' from your Firebase Console and try again.",
            );
          }
          rethrow;
        }
      }
      rethrow;
    } catch (e) {
      debugPrint("Preset login general error: $e");
      rethrow;
    }
  }

  // Update user role in Firestore
  Future<void> updateUserRole(String uid, String newRole) async {
    try {
      await _db.collection('users').doc(uid).update({'role': newRole});
    } catch (e) {
      debugPrint("Update role error: $e");
    }
  }
}
