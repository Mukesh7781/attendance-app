import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import 'login_screen.dart';
import 'role_selector.dart';
import 'select_role_screen.dart'; // Add this import

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();
    final dbService = DatabaseService();

    return StreamBuilder<User?>(
      stream: authService.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        
        if (snapshot.hasData) {
          final user = snapshot.data!;
          
          return StreamBuilder<DocumentSnapshot>(
            stream: dbService.getUserStream(user.uid),
            builder: (context, userSnapshot) {
              if (userSnapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }
              
              // Check if user document exists and has role
              if (!userSnapshot.hasData || 
                  !userSnapshot.data!.exists || 
                  (userSnapshot.data!.data() as Map<String, dynamic>)?['role'] == null) {
                return SelectRoleScreen(); // Redirect to role selection
              }
              
              // User has role, proceed to dashboard
              return const RoleSelector();
            },
          );
        }
        
        return const LoginScreen();
      },
    );
  }
}