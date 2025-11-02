import 'package:cloud_firestore/cloud_firestore.dart';

class CourseModel {
  final String id;
  final String name;
  final String code;
  final int credits;
  final String instructorId;
  final Timestamp? createdAt;

  CourseModel({
    required this.id,
    required this.name,
    required this.code,
    required this.credits,
    required this.instructorId,
    this.createdAt,
  });

  factory CourseModel.fromMap(Map<String, dynamic> map, String id) {
    return CourseModel(
      id: id,
      name: map['name'] ?? '',
      code: map['code'] ?? '',
      credits: map['credits'] ?? 0,
      instructorId: map['instructorId'] ?? '',
      createdAt: map['createdAt'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'code': code,
      'credits': credits,
      'instructorId': instructorId,
      'createdAt': createdAt ?? FieldValue.serverTimestamp(),
    };
  }
}
