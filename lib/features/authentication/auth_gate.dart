// lib/features/authentication/auth_gate.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:quickbite/core/services/auth_service.dart';
import 'package:quickbite/features/authentication/screens/auth_screen.dart';
import 'package:quickbite/features/home/screens/home_screen.dart'; // We will create this
import 'package:quickbite/features/main/main_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: AuthService().authStateChanges,
      builder: (context, snapshot) {
        // User is not logged in, show the authentication screen
        if (!snapshot.hasData) {
          return const AuthScreen();
        }
        // User is logged in, show the home screen
        return const MainScreen();
      },
    );
  }
}