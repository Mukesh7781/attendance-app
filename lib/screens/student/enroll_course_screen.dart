import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/auth_service.dart';
import '../../services/database_service.dart';

class EnrollCourseScreen extends StatelessWidget {
  const EnrollCourseScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();
    final dbService = DatabaseService();
    final user = authService.currentUser!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Available Courses'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: dbService.getAllCourses(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('No courses available.'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final course = snapshot.data!.docs[index];
              final courseData = course.data() as Map<String, dynamic>;

              return FutureBuilder<DocumentSnapshot>(
                future: dbService.getEnrollmentStatus(course.id, user.uid),
                builder: (context, enrollmentSnapshot) {
                  final isEnrolled = enrollmentSnapshot.hasData && enrollmentSnapshot.data!.exists;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    child: ListTile(
                      leading: CircleAvatar(
                        child: Text(courseData['code'][0]),
                      ),
                      title: Text(courseData['name']),
                      subtitle: Text(
                        '${courseData['code']} • ${courseData['credits']} Credits',
                      ),
                      trailing: isEnrolled
                          ? const Chip(
                              label: Text('Enrolled'),
                              backgroundColor: Colors.green,
                            )
                          : ElevatedButton(
                              onPressed: () async {
                                try {
                                  await dbService.enrollStudent(course.id, user.uid);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Enrolled successfully!'),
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
                              },
                              child: const Text('Enroll'),
                            ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}