import 'course.dart';

class Enrollment {
  final int enrollmentId;
  final int progressPercentage;
  final String paymentStatus;
  final String? enrolledAt;
  final String? lastAccessedAt;
  final Course course;

  Enrollment({
    required this.enrollmentId,
    required this.progressPercentage,
    required this.paymentStatus,
    this.enrolledAt,
    this.lastAccessedAt,
    required this.course,
  });

  factory Enrollment.fromJson(Map<String, dynamic> json) {
    return Enrollment(
      enrollmentId: json['enrollment_id'] as int,
      progressPercentage: json['progress_percentage'] as int? ?? 0,
      paymentStatus: json['payment_status'] as String? ?? 'completed',
      enrolledAt: json['enrolled_at'] as String?,
      lastAccessedAt: json['last_accessed_at'] as String?,
      course: Course.fromJson(json), // Since formatEnrollment merges course properties at root level
    );
  }
}
