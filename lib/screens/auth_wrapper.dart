import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../models/issue.dart' as models;
import 'login_screen.dart';
import 'citizen_dashboard.dart';
import 'authority_dashboard.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Show loading while checking auth state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }
        
        // If user is not logged in, show login screen
        if (snapshot.data == null) {
          return const LoginScreen();
        }
        
        // If user is logged in, determine dashboard based on role
        return FutureBuilder<models.UserRole?>(
          future: AuthService().getUserRole(),
          builder: (context, roleSnapshot) {
            if (roleSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(
                  child: CircularProgressIndicator(),
                ),
              );
            }
            
            // Default to citizen if role not found
            if (roleSnapshot.data == models.UserRole.authority) {
              return const AuthorityDashboard();
            } else {
              return const CitizenDashboard();
            }
          },
        );
      },
    );
  }
}
