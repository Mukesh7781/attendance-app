import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/database_service.dart';

class InstructorCourseDetail extends StatelessWidget {
  final String courseId;
  final String courseName;

  const InstructorCourseDetail({
    Key? key,
    required this.courseId,
    required this.courseName,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final dbService = DatabaseService();

    return Scaffold(
      appBar: AppBar(
        title: Text(courseName),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: dbService.getCourseEnrollments(courseId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('No students enrolled yet.'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final enrollment = snapshot.data!.docs[index];
              final studentId = enrollment['studentId'];

              return FutureBuilder<DocumentSnapshot>(
                future: dbService.getUserData(studentId),
                builder: (context, userSnapshot) {
                  if (!userSnapshot.hasData) {
                    return const Card(
                      child: ListTile(title: Text('Loading...')),
                    );
                  }

                  final userData = userSnapshot.data!.data() as Map<String, dynamic>?;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: CircleAvatar(
                        child: Text(userData?['email'][0].toUpperCase() ?? 'S'),
                      ),
                      title: Text(userData?['email'] ?? 'Unknown'),
                      trailing: IconButton(
                        icon: const Icon(Icons.check_circle_outline),
                        onPressed: () {
                          _markAttendance(context, studentId);
                        },
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          _markAttendanceForAll(context);
        },
        icon: const Icon(Icons.done_all),
        label: const Text('Mark All Present'),
      ),
    );
  }

  Future<void> _markAttendance(BuildContext context, String studentId) async {
    final dbService = DatabaseService();
    try {
      await dbService.markAttendance(courseId, studentId, 'present');

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Attendance marked!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 1),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _markAttendanceForAll(BuildContext context) async {
    final dbService = DatabaseService();
    try {
      final enrollments = await dbService.getCourseEnrollments(courseId).first;
      final studentIds = enrollments.docs.map((doc) => doc['studentId'] as String).toList();

      await dbService.markAttendanceForAll(courseId, studentIds);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Attendance marked for all students!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
