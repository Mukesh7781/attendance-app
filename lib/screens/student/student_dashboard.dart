import 'package:attendence_app/screens/student/studentcourseattendence.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/auth_service.dart';
import '../../services/database_service.dart';

class StudentDashboard extends StatefulWidget {
  const StudentDashboard({Key? key}) : super(key: key);

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  final _authService = AuthService();
  final _dbService = DatabaseService();
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Courses'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await _authService.signOut();
            },
          ),
        ],
      ),
      body: _selectedIndex == 0
          ? _buildAvailableCourses(user.uid)
          : _buildMyAttendance(user.uid),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.school),
            label: 'Available Courses',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment),
            label: 'My Attendance',
          ),
        ],
      ),
    );
  }

  Widget _buildAvailableCourses(String studentId) {
    return StreamBuilder<QuerySnapshot>(
      stream: _dbService.getAllCourses(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text('No courses available.'));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            final course = snapshot.data!.docs[index];
            final courseData = course.data() as Map<String, dynamic>;

            return StreamBuilder<QuerySnapshot>(
              stream: _dbService.getStudentEnrollments(studentId),
              builder: (context, enrollmentSnapshot) {
                if (enrollmentSnapshot.connectionState == ConnectionState.waiting) {
                  return _buildCourseCard(courseData, course.id, false, true);
                }

                final isEnrolled = enrollmentSnapshot.hasData &&
                    enrollmentSnapshot.data!.docs.any((enrollment) =>
                        enrollment['courseId'] == course.id);

                return _buildCourseCard(courseData, course.id, isEnrolled, false);
              },
            );
          },
        );
      },
    );
  }

  Widget _buildCourseCard(Map<String, dynamic> courseData, String courseId, bool isEnrolled, bool isLoading) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: ListTile(
        leading: CircleAvatar(
          child: Text(courseData['code']?[0] ?? 'C'),
        ),
        title: Text(courseData['name'] ?? 'Unknown Course'),
        subtitle: Text('${courseData['code'] ?? 'N/A'} • ${courseData['credits'] ?? '0'} Credits'),
        trailing: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : isEnrolled
                ? const Chip(
                    label: Text('Enrolled'),
                    backgroundColor: Colors.green,
                  )
                : ElevatedButton(
                    onPressed: () => _enrollInCourse(context, courseId, _authService.currentUser!.uid),
                    child: const Text('Enroll'),
                  ),
        onTap: isEnrolled && !isLoading
            ? () => _viewCourseAttendance(context, courseId, courseData['name'] ?? 'Course')
            : null,
      ),
    );
  }

  Widget _buildMyAttendance(String studentId) {
    return StreamBuilder<QuerySnapshot>(
      stream: _dbService.getStudentEnrollments(studentId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.school, size: 50, color: Colors.grey),
                SizedBox(height: 16),
                Text(
                  'You are not enrolled in any courses yet.',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
                SizedBox(height: 8),
                Text(
                  'Go to "Available Courses" to enroll in courses',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            final enrollment = snapshot.data!.docs[index];
            final courseId = enrollment['courseId'];

            return FutureBuilder<DocumentSnapshot>(
              future: _dbService.getCourseData(courseId),
              builder: (context, courseSnapshot) {
                if (courseSnapshot.connectionState == ConnectionState.waiting) {
                  return const Card(
                    child: ListTile(
                      leading: CircleAvatar(child: Text('...')),
                      title: Text('Loading...'),
                    ),
                  );
                }

                if (!courseSnapshot.hasData || !courseSnapshot.data!.exists) {
                  return const SizedBox(); // Course might have been deleted
                }

                final courseData = courseSnapshot.data!.data() as Map<String, dynamic>?;
                if (courseData == null) return const SizedBox();

                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text(courseData['code']?[0] ?? 'C'),
                    ),
                    title: Text(courseData['name'] ?? 'Unknown Course'),
                    subtitle: Text('${courseData['code'] ?? 'N/A'}'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _viewCourseAttendance(context, courseId, courseData['name'] ?? 'Course'),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Future<void> _enrollInCourse(BuildContext context, String courseId, String studentId) async {
    try {
      await _dbService.enrollStudent(courseId, studentId);
      
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Successfully enrolled in course!'),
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

  void _viewCourseAttendance(BuildContext context, String courseId, String courseName) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StudentCourseAttendance(
          courseId: courseId,
          courseName: courseName,
          studentId: _authService.currentUser!.uid,
        ),
      ),
    );
  }
}