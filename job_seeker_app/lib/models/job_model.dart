/// Job Model
/// Represents a job listing in the system
/// 
/// This model stores information about available job positions
/// Used in the Job Seeker App's home screen
class JobModel {
  /// Unique identifier for the job
  final String jobId;
  
  /// Job title (e.g., "Software Developer")
  final String title;
  
  /// Company name offering the job
  final String company;
  
  /// Job location (e.g., "Mumbai, India")
  final String location;
  
  /// Salary range (optional, e.g., "₹5L - ₹8L per annum")
  final String? salaryRange;
  
  /// Job description
  final String description;

  /// Constructor
  /// 
  /// [jobId] - Unique identifier
  /// [title] - Job title
  /// [company] - Company name
  /// [location] - Job location
  /// [salaryRange] - Optional salary range
  /// [description] - Job description
  JobModel({
    required this.jobId,
    required this.title,
    required this.company,
    required this.location,
    this.salaryRange,
    required this.description,
  });

  /// Convert model to JSON
  Map<String, dynamic> toJson() {
    return {
      'jobId': jobId,
      'title': title,
      'company': company,
      'location': location,
      'salaryRange': salaryRange,
      'description': description,
    };
  }

  /// Create model from JSON
  factory JobModel.fromJson(Map<String, dynamic> json) {
    return JobModel(
      jobId: json['jobId'] as String,
      title: json['title'] as String,
      company: json['company'] as String,
      location: json['location'] as String,
      salaryRange: json['salaryRange'] as String?,
      description: json['description'] as String,
    );
  }
}

