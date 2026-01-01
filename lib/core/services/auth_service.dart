// lib/core/services/auth_service.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:quickbite/core/services/firestore_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirestoreService _firestoreService = FirestoreService();
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // SIGN IN: Returns error message string on failure, null on success.
  Future<String?> signInWithEmailPassword(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return null; // Success
    } on FirebaseAuthException catch (e) {
      // Handles specific Firebase auth errors (e.g., user-not-found, wrong-password)
      return e.message;
    } catch (e) {
      // Handles any other generic errors (e.g., network issues)
      return 'An unexpected error occurred. Please try again.';
    }
  }

  // SIGN UP: Returns error message string on failure, null on success.
  Future<String?> signUpWithEmailPassword(String email, String password) async {
    try {
      // 1. Create user in Firebase Auth
      UserCredential result = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      User? newUser = result.user;

      if (newUser != null) {
        // 2. Create a new user document in Firestore
        await _firestoreService.createUserDocument(newUser);
      }
      return null; // Sign-up successful
    } on FirebaseAuthException catch (e) {
      return e.message;
    } catch (e) {
      return 'An unexpected error occurred. Please try again.';
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}