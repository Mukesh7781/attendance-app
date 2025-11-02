import 'package:cloud_firestore/cloud_firestore.dart';

class AttendanceModel {
  final String id;
  final String courseId;
  final String studentId;
  final String status;
  final Timestamp date;

  AttendanceModel({
    required this.id,
    required this.courseId,
    required this.studentId,
    required this.status,
    required this.date,
  });

  factory AttendanceModel.fromMap(Map<String, dynamic> map, String id) {
    return AttendanceModel(
      id: id,
      courseId: map['courseId'] ?? '',
      studentId: map['studentId'] ?? '',
      status: map['status'] ?? 'absent',
      date: map['date'] ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'courseId': courseId,
      'studentId': studentId,
      'status': status,
      'date': date,
    };
  }
}