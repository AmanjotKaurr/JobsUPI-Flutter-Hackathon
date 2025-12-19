/// Student Model
/// Represents a student/job seeker in the system
/// 
/// This model stores information about students who are associated with an NSDC
/// The phone number is used as a unique identifier to track registration
class StudentModel {
  /// Unique identifier for the student
  final String studentId;
  
  /// Full name of the student
  final String fullName;
  
  /// Phone number - used as unique identifier for tracking registration
  /// This is how NSDC tracks if a student has registered
  final String phoneNumber;
  
  /// ID of the NSDC this student is associated with
  final String nsdcId;
  
  /// Timestamp when the student registered on the app
  /// null if student hasn't registered yet
  final DateTime? registeredAt;

  /// Constructor
  /// 
  /// [studentId] - Unique identifier (e.g., "STU001")
  /// [fullName] - Student's full name
  /// [phoneNumber] - Phone number (must be unique)
  /// [nsdcId] - Associated NSDC ID
  /// [registeredAt] - Registration timestamp (null if not registered)
  StudentModel({
    required this.studentId,
    required this.fullName,
    required this.phoneNumber,
    required this.nsdcId,
    this.registeredAt,
  });

  /// Check if student has registered
  /// Returns true if registeredAt is not null
  bool get isRegistered => registeredAt != null;

  /// Convert model to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'studentId': studentId,
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'nsdcId': nsdcId,
      'registeredAt': registeredAt?.toIso8601String(),
    };
  }

  /// Create model from JSON
  factory StudentModel.fromJson(Map<String, dynamic> json) {
    return StudentModel(
      studentId: json['studentId'] as String,
      fullName: json['fullName'] as String,
      phoneNumber: json['phoneNumber'] as String,
      nsdcId: json['nsdcId'] as String,
      registeredAt: json['registeredAt'] != null
          ? DateTime.parse(json['registeredAt'] as String)
          : null,
    );
  }

  /// Create a copy with optional field updates
  StudentModel copyWith({
    String? studentId,
    String? fullName,
    String? phoneNumber,
    String? nsdcId,
    DateTime? registeredAt,
  }) {
    return StudentModel(
      studentId: studentId ?? this.studentId,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      nsdcId: nsdcId ?? this.nsdcId,
      registeredAt: registeredAt ?? this.registeredAt,
    );
  }
}

