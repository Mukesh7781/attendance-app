import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import 'student/student_dashboard.dart';
import 'instructor/instructor_dashboard.dart';

class RoleSelector extends StatelessWidget {
  const RoleSelector({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();
    final dbService = DatabaseService();
    final user = authService.currentUser!;

    return StreamBuilder<DocumentSnapshot>(
      stream: dbService.getUserStream(user.uid),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final userData = snapshot.data!.data() as Map<String, dynamic>?;
        final role = userData?['role'] ?? 'student';
       print('🔥 Logged in user: ${user.email}, role from Firestore: $role');


        if (role == 'instructor') {
          return const InstructorDashboard();
        }
        return const StudentDashboard();
      },
    );
  }
}