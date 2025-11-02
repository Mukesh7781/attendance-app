import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/database_service.dart';

class StudentCourseAttendance extends StatefulWidget {
  final String courseId;
  final String courseName;
  final String studentId;

  const StudentCourseAttendance({
    Key? key,
    required this.courseId,
    required this.courseName,
    required this.studentId,
  }) : super(key: key);

  @override
  State<StudentCourseAttendance> createState() => _StudentCourseAttendanceState();
}

class _StudentCourseAttendanceState extends State<StudentCourseAttendance> {
  final _dbService = DatabaseService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.courseName),
      ),
      body: Column(
        children: [
          _buildAttendanceStats(),
          const SizedBox(height: 16),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Attendance History',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: _buildAttendanceHistory(),
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceStats() {
    return StreamBuilder<QuerySnapshot>(
      stream: _dbService.getStudentAttendance(widget.courseId, widget.studentId),
      builder: (context, snapshot) {
        // Show loading while connecting
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildStatsCard(0, 0, 0.0);
        }

        // Show error if any
        if (snapshot.hasError) {
          return Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Icon(Icons.error, color: Colors.red, size: 40),
                  const SizedBox(height: 8),
                  Text('Error: ${snapshot.error}'),
                ],
              ),
            ),
          );
        }

        // Process attendance data
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _buildStatsCard(0, 0, 0.0);
        }

        final attendanceRecords = snapshot.data!.docs;
        final totalClasses = attendanceRecords.length;
        final presentClasses = attendanceRecords.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          // Check both possible field names
          final status = data['status'] ?? data['attendanceStatus'];
          return status == 'present';
        }).length;

        final attendancePercentage = totalClasses > 0 ? (presentClasses / totalClasses * 100) : 0.0;

        return _buildStatsCard(totalClasses, presentClasses, attendancePercentage);
      },
    );
  }

  Widget _buildStatsCard(int totalClasses, int presentClasses, double attendancePercentage) {
    // Convert to double for LinearProgressIndicator
    double progressValue = totalClasses > 0 ? presentClasses / totalClasses : 0.0;

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              'Attendance Summary',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem('Total', totalClasses.toString(), Icons.calendar_today),
                _buildStatItem('Present', presentClasses.toString(), Icons.check_circle),
                _buildStatItem('Percentage', '${attendancePercentage.toStringAsFixed(1)}%', Icons.percent),
              ],
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: progressValue, // Now this is definitely a double
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(
                attendancePercentage >= 75 ? Colors.green : Colors.orange,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              attendancePercentage >= 75 ? 'Good Attendance!' : 'Attendance needs improvement',
              style: TextStyle(
                color: attendancePercentage >= 75 ? Colors.green : Colors.orange,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.blue),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildAttendanceHistory() {
    return StreamBuilder<QuerySnapshot>(
      stream: _dbService.getStudentAttendance(widget.courseId, widget.studentId),
      builder: (context, snapshot) {
        // Show loading while connecting
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        // Show error if any
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error, color: Colors.red, size: 50),
                const SizedBox(height: 16),
                Text(
                  'Error loading attendance',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  '${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }

        // Check if data exists
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.calendar_today, size: 50, color: Colors.grey),
                SizedBox(height: 16),
                Text(
                  'No attendance records yet',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
                SizedBox(height: 8),
                Text(
                  'Attendance will appear here once marked by your instructor',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          );
        }

        final attendanceRecords = snapshot.data!.docs;

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: attendanceRecords.length,
          itemBuilder: (context, index) {
            final record = attendanceRecords[index];
            final data = record.data() as Map<String, dynamic>;
            
            // Handle different possible field names
            final timestamp = data['timestamp'] ?? data['date'];
            final status = data['status'] ?? data['attendanceStatus'] ?? 'unknown';
            
            DateTime date;
            if (timestamp is Timestamp) {
              date = timestamp.toDate();
            } else if (timestamp is DateTime) {
              date = timestamp;
            } else {
              date = DateTime.now();
            }

            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: Icon(
                  status == 'present' ? Icons.check_circle : Icons.cancel,
                  color: status == 'present' ? Colors.green : Colors.red,
                ),
                title: Text(
                  '${_formatDate(date)} - ${_formatTime(date)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: const Text('Class session'),
                trailing: Chip(
                  label: Text(
                    status.toUpperCase(),
                    style: TextStyle(
                      color: status == 'present' ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  backgroundColor: status == 'present' 
                      ? Colors.green[50] 
                      : Colors.red[50],
                ),
              ),
            );
          },
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatTime(DateTime date) {
    return '${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}