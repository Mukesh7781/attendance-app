import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../services/auth_service.dart';
import '../../services/database_service.dart';

class StudentCourseDetail extends StatelessWidget {
  final String courseId;
  final String courseName;

  const StudentCourseDetail({
    Key? key,
    required this.courseId,
    required this.courseName,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();
    final dbService = DatabaseService();
    final user = authService.currentUser!;

    return Scaffold(
      appBar: AppBar(
        title: Text(courseName),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: dbService.getStudentAttendance(user.uid, courseId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('No attendance records yet.'),
            );
          }

          final records = snapshot.data!.docs;
          final totalClasses = records.length;
          final presentClasses = records.where((doc) => doc['status'] == 'present').length;
          final attendancePercentage = totalClasses > 0 ? (presentClasses / totalClasses * 100) : 0;

          return Column(
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                color: Colors.indigo.shade50,
                child: Column(
                  children: [
                    Text(
                      '${attendancePercentage.toStringAsFixed(1)}%',
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Present: $presentClasses / $totalClasses',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: records.length,
                  itemBuilder: (context, index) {
                    final record = records[index].data() as Map<String, dynamic>;
                    final date = (record['date'] as Timestamp).toDate();
                    final status = record['status'];

                    return Card(
                      child: ListTile(
                        leading: Icon(
                          status == 'present' ? Icons.check_circle : Icons.cancel,
                          color: status == 'present' ? Colors.green : Colors.red,
                        ),
                        title: Text(DateFormat('MMM dd, yyyy').format(date)),
                        subtitle: Text(DateFormat('hh:mm a').format(date)),
                        trailing: Chip(
                          label: Text(
                            status.toUpperCase(),
                            style: const TextStyle(fontSize: 12),
                          ),
                          backgroundColor: status == 'present'
                              ? Colors.green.shade100
                              : Colors.red.shade100,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}