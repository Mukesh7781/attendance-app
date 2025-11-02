import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/course_model.dart';

class DatabaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get user role
  Future<String> getUserRole(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    return doc.data()?['role'] ?? 'student';
  }

  // Create course
  Future<void> createCourse(CourseModel course) async {
    await _firestore.collection('courses').add(course.toMap());
  }

  // Get courses for instructor
  Stream<QuerySnapshot> getInstructorCourses(String instructorId) {
    return _firestore
        .collection('courses')
        .where('instructorId', isEqualTo: instructorId)
        .snapshots();
  }

  // Get all courses
  Stream<QuerySnapshot> getAllCourses() {
    return _firestore.collection('courses').snapshots();
  }

  // Get course by ID
  Future<DocumentSnapshot> getCourse(String courseId) {
    return _firestore.collection('courses').doc(courseId).get();
  }

  // Enroll student in course - UPDATED METHOD
  Future<void> enrollStudent(String courseId, String studentId) async {
    await _firestore
        .collection('enrollments')
        .doc('${courseId}_$studentId') // Use composite ID to prevent duplicates
        .set({
          'studentId': studentId,
          'courseId': courseId,
          'enrolledAt': FieldValue.serverTimestamp(),
        });
  }

  // Get student enrollments
  Stream<QuerySnapshot> getStudentEnrollments(String studentId) {
    return _firestore
        .collection('enrollments')
        .where('studentId', isEqualTo: studentId)
        .snapshots();
  }

  // Check if student is enrolled - UPDATED METHOD
  Future<DocumentSnapshot> getEnrollmentStatus(String courseId, String studentId) {
    return _firestore
        .collection('enrollments')
        .doc('${courseId}_$studentId')
        .get();
  }

  // Get course enrollments
  Stream<QuerySnapshot> getCourseEnrollments(String courseId) {
    return _firestore
        .collection('enrollments')
        .where('courseId', isEqualTo: courseId)
        .snapshots();
  }

  // Mark attendance
  Future<void> markAttendance(String courseId, String studentId, String status) async {
    await _firestore.collection('attendance').add({
      'courseId': courseId,
      'studentId': studentId,
      'status': status,
      'timestamp': FieldValue.serverTimestamp(), // Changed from 'date' to 'timestamp'
      
    });
  }

  // Mark attendance for all students
  Future<void> markAttendanceForAll(String courseId, List<String> studentIds) async {
    final batch = _firestore.batch();

    for (var studentId in studentIds) {
      final attendanceRef = _firestore.collection('attendance').doc();
      batch.set(attendanceRef, {
        'courseId': courseId,
        'studentId': studentId,
        'status': 'present',
        'timestamp': FieldValue.serverTimestamp(), // Changed from 'date' to 'timestamp'
      });
    }

    await batch.commit();
  }

  // Get student attendance for course - UPDATED METHOD
  Stream<QuerySnapshot> getStudentAttendance(String courseId, String studentId) {
    return _firestore
        .collection('attendance')
        .where('courseId', isEqualTo: courseId)
        .where('studentId', isEqualTo: studentId)
        .orderBy('timestamp', descending: true) // Changed from 'date' to 'timestamp'
        .snapshots();
  }

  // Get user data
  Future<DocumentSnapshot> getUserData(String uid) {
    return _firestore.collection('users').doc(uid).get();
  }

  // Get user stream
  Stream<DocumentSnapshot> getUserStream(String uid) {
    return _firestore.collection('users').doc(uid).snapshots();
  }

  // NEW METHOD: Get course data
  Future<DocumentSnapshot> getCourseData(String courseId) {
    return _firestore.collection('courses').doc(courseId).get();
  }
}