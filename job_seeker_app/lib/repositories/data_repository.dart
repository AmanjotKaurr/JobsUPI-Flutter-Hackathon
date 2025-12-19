import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../models/nsdc_model.dart';
import '../models/student_model.dart';
import '../models/message_model.dart';
import '../models/job_model.dart';
import '../utils/shared_storage_helper.dart';

/// Data Repository
/// 
/// This class handles all data operations using Hive (local database)
/// It manages NSDCs, Students, Messages, and Jobs
/// 
/// Think of this as the "database manager" for the Job Seeker app
class DataRepository {
  // Hive box names - these are like database tables
  static const String _nsdcBoxName = 'nsdcs';
  static const String _studentBoxName = 'students';
  static const String _messageBoxName = 'messages';
  static const String _jobBoxName = 'jobs';

  // Track if already initialized
  bool _isInitialized = false;

  /// Initialize Hive and open all boxes
  /// This must be called before using the repository
  /// Uses shared storage path so both apps can access the same data
  Future<void> init() async {
    if (_isInitialized) return;
    
    try {
      // Get shared external storage directory
      // This allows both apps to share the same Hive boxes
      Directory? directory;
      try {
        if (Platform.isAndroid) {
          // Use external storage directory that both apps can access
          directory = await getExternalStorageDirectory();
          if (directory != null) {
            // Navigate to parent and create shared directory
            // Both apps will use: /storage/emulated/0/Android/data/shared_hive
            final parentDir = directory.parent;
            final sharedDir = Directory('${parentDir.path}/shared_hive');
            if (!await sharedDir.exists()) {
              await sharedDir.create(recursive: true);
            }
            Hive.init(sharedDir.path);
          } else {
            // Fallback to default if external storage not available
            await Hive.initFlutter();
          }
        } else {
          // For iOS/other platforms, use default
          await Hive.initFlutter();
        }
      } catch (e) {
        // Fallback to default initialization
        print('Shared storage init failed, using default: $e');
        await Hive.initFlutter();
      }
      
      // Open boxes (like opening database tables)
      // Use isBoxOpen to check if already open to avoid errors
      if (!Hive.isBoxOpen(_nsdcBoxName)) {
        await Hive.openBox(_nsdcBoxName);
      }
      if (!Hive.isBoxOpen(_studentBoxName)) {
        await Hive.openBox(_studentBoxName);
      }
      if (!Hive.isBoxOpen(_messageBoxName)) {
        await Hive.openBox(_messageBoxName);
      }
      if (!Hive.isBoxOpen(_jobBoxName)) {
        await Hive.openBox(_jobBoxName);
      }
      
      // Initialize with sample data if boxes are empty
      await _initializeSampleData();
      
      _isInitialized = true;
    } catch (e) {
      // If initialization fails, try to continue anyway
      print('Hive initialization error: $e');
      _isInitialized = true; // Mark as initialized to prevent retry loops
    }
  }

  /// Initialize sample data for testing
  /// This creates some default NSDCs, jobs, and sample students
  Future<void> _initializeSampleData() async {
    final nsdcBox = Hive.box(_nsdcBoxName);
    final jobBox = Hive.box(_jobBoxName);

    // Only add sample data if boxes are empty
    if (nsdcBox.isEmpty) {
      // Create sample NSDCs (same as NSDC app)
      final nsdcs = [
        NSDCModel(
          nsdcId: 'NSDC001',
          name: 'Delhi Skill Development Center',
          location: 'New Delhi, India',
        ),
        NSDCModel(
          nsdcId: 'NSDC002',
          name: 'Mumbai Training Institute',
          location: 'Mumbai, Maharashtra',
        ),
        NSDCModel(
          nsdcId: 'NSDC003',
          name: 'Bangalore Career Center',
          location: 'Bangalore, Karnataka',
        ),
      ];

      // Save NSDCs to Hive
      for (final nsdc in nsdcs) {
        await nsdcBox.put(nsdc.nsdcId, nsdc.toJson());
      }
    }

    // Add sample jobs if box is empty
    if (jobBox.isEmpty) {
      final jobs = [
        JobModel(
          jobId: 'JOB001',
          title: 'Flutter Developer',
          company: 'Tech Solutions Inc.',
          location: 'Bangalore, Karnataka',
          salaryRange: '₹6L - ₹10L per annum',
          description: 'We are looking for an experienced Flutter developer to join our mobile team.',
        ),
        JobModel(
          jobId: 'JOB002',
          title: 'UI/UX Designer',
          company: 'Creative Design Studio',
          location: 'Mumbai, Maharashtra',
          salaryRange: '₹5L - ₹8L per annum',
          description: 'Join our design team and create beautiful user experiences.',
        ),
        JobModel(
          jobId: 'JOB003',
          title: 'Data Analyst',
          company: 'Analytics Pro',
          location: 'New Delhi, India',
          salaryRange: '₹4L - ₹7L per annum',
          description: 'Analyze data and provide insights to drive business decisions.',
        ),
        JobModel(
          jobId: 'JOB004',
          title: 'Backend Developer',
          company: 'Cloud Services Ltd.',
          location: 'Hyderabad, Telangana',
          salaryRange: '₹7L - ₹12L per annum',
          description: 'Build scalable backend systems using Node.js and Python.',
        ),
        JobModel(
          jobId: 'JOB005',
          title: 'Marketing Executive',
          company: 'Digital Marketing Hub',
          location: 'Pune, Maharashtra',
          salaryRange: '₹3L - ₹6L per annum',
          description: 'Drive marketing campaigns and grow our digital presence.',
        ),
        JobModel(
          jobId: 'JOB006',
          title: 'Product Manager',
          company: 'Innovation Labs',
          location: 'Gurgaon, Haryana',
          salaryRange: '₹10L - ₹15L per annum',
          description: 'Lead product development and strategy for our mobile apps.',
        ),
      ];

      // Save jobs to Hive
      for (final job in jobs) {
        await jobBox.put(job.jobId, job.toJson());
      }
    }
  }

  // ==================== NSDC Operations ====================

  /// Get all NSDCs
  List<NSDCModel> getAllNSDCs() {
    final box = Hive.box(_nsdcBoxName);
    final nsdcs = <NSDCModel>[];
    
    // Read all NSDCs from Hive
    for (final key in box.keys) {
      final data = box.get(key);
      if (data != null) {
        final jsonData = Map<String, dynamic>.from(data as Map);
        nsdcs.add(NSDCModel.fromJson(jsonData));
      }
    }
    
    return nsdcs;
  }

  /// Get NSDC by ID
  NSDCModel? getNSDCById(String nsdcId) {
    final box = Hive.box(_nsdcBoxName);
    final data = box.get(nsdcId);
    
    if (data == null) return null;
    final jsonData = Map<String, dynamic>.from(data as Map);
    return NSDCModel.fromJson(jsonData);
  }

  // ==================== Student Operations ====================

  /// Get student by phone number
  /// This is used to check if student is already registered
  StudentModel? getStudentByPhone(String phoneNumber) {
    final box = Hive.box(_studentBoxName);
    
    // Search through all students
    for (final key in box.keys) {
      final data = box.get(key);
      if (data != null) {
        final jsonData = Map<String, dynamic>.from(data as Map);
        final student = StudentModel.fromJson(jsonData);
        
        if (student.phoneNumber == phoneNumber) {
          return student;
        }
      }
    }
    
    return null;
  }

  /// Register a new student
  /// Creates a new student record with registration timestamp
  Future<StudentModel> registerStudent({
    required String fullName,
    required String phoneNumber,
    required String nsdcId,
  }) async {
    final box = Hive.box(_studentBoxName);
    
    // Check if phone number already exists
    final existing = getStudentByPhone(phoneNumber);
    if (existing != null) {
      throw Exception('Phone number already registered');
    }
    
    // Create new student
    final studentId = 'STU_${DateTime.now().millisecondsSinceEpoch}';
    final student = StudentModel(
      studentId: studentId,
      fullName: fullName,
      phoneNumber: phoneNumber,
      nsdcId: nsdcId,
      registeredAt: DateTime.now(),
    );
    
    // FIRST: Save to shared storage (PRIMARY - this is what NSDC app reads)
    // This ensures real-time sync with NSDC app
    print('📤 [REAL-TIME] Writing student to shared storage FIRST...');
    try {
      await SharedStorageHelper.putInBox('students', studentId, student.toJson());
      print('✅✅✅ [REAL-TIME] Successfully wrote student to shared storage: ${student.fullName}');
      
      // Verify it was written
      final verify = await SharedStorageHelper.getFromBox('students', studentId);
      if (verify != null) {
        print('✅ Verification: Student exists in shared storage');
      } else {
        print('❌ Verification FAILED: Student NOT in shared storage!');
      }
    } catch (e) {
      print('❌❌❌ [CRITICAL] Failed to write student to shared storage: $e');
      print('Stack trace: ${StackTrace.current}');
      // Still continue to save locally
    }
    
    // SECOND: Also save to local Hive (for Job Seeker app's own use)
    await box.put(studentId, student.toJson());
    print('💾 Saved student to local Hive: ${student.fullName} (${student.phoneNumber})');
    
    return student;
  }

  /// Update an existing student
  /// PRIORITIZES shared storage for real-time sync
  Future<void> updateStudent(StudentModel student) async {
    // FIRST: Update in shared storage (PRIMARY - for real-time sync)
    print('📤 [REAL-TIME] Updating student in shared storage FIRST...');
    try {
      await SharedStorageHelper.putInBox('students', student.studentId, student.toJson());
      print('✅✅✅ [REAL-TIME] Successfully updated student in shared storage: ${student.fullName}');
      
      // Verify update
      final verify = await SharedStorageHelper.getFromBox('students', student.studentId);
      if (verify != null && verify['registeredAt'] != null) {
        print('✅ Verification: Student registration status updated in shared storage');
      }
    } catch (e) {
      print('❌❌❌ [CRITICAL] Failed to update student in shared storage: $e');
      print('Stack trace: ${StackTrace.current}');
    }
    
    // SECOND: Also update in local Hive
    final box = Hive.box(_studentBoxName);
    await box.put(student.studentId, student.toJson());
    print('💾 Updated student in local Hive: ${student.fullName}');
  }

  /// Get current logged-in student
  /// In a real app, this would come from authentication
  /// For now, we store it in a simple variable
  StudentModel? _currentStudent;
  
  StudentModel? getCurrentStudent() => _currentStudent;
  
  void setCurrentStudent(StudentModel student) {
    _currentStudent = student;
  }

  // ==================== Job Operations ====================

  /// Get all jobs
  List<JobModel> getAllJobs() {
    final box = Hive.box(_jobBoxName);
    final jobs = <JobModel>[];
    
    // Read all jobs from Hive
    for (final key in box.keys) {
      final data = box.get(key);
      if (data != null) {
        final jsonData = Map<String, dynamic>.from(data as Map);
        jobs.add(JobModel.fromJson(jsonData));
      }
    }
    
    return jobs;
  }

  /// Get job by ID
  JobModel? getJobById(String jobId) {
    final box = Hive.box(_jobBoxName);
    final data = box.get(jobId);
    
    if (data == null) return null;
    final jsonData = Map<String, dynamic>.from(data as Map);
    return JobModel.fromJson(jsonData);
  }

  // ==================== Message Operations ====================

  /// Get all messages between student and NSDC
  List<MessageModel> getMessages(String studentPhone, String nsdcId) {
    final box = Hive.box(_messageBoxName);
    final messages = <MessageModel>[];
    
    // Get all messages
    for (final key in box.keys) {
      final data = box.get(key);
      if (data != null) {
        final jsonData = Map<String, dynamic>.from(data as Map);
        final message = MessageModel.fromJson(jsonData);
        
        // Filter messages for this conversation
        if ((message.from == studentPhone && message.to == nsdcId) ||
            (message.from == nsdcId && message.to == studentPhone)) {
          messages.add(message);
        }
      }
    }
    
    // Sort by timestamp (oldest first)
    messages.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    return messages;
  }

  /// Send a message from student to NSDC
  Future<void> sendMessage({
    required String studentPhone,
    required String nsdcId,
    required String text,
  }) async {
    final box = Hive.box(_messageBoxName);
    final messageId = 'MSG_${DateTime.now().millisecondsSinceEpoch}';
    
    final message = MessageModel(
      messageId: messageId,
      from: studentPhone,
      to: nsdcId,
      text: text,
      timestamp: DateTime.now(),
    );
    
    await box.put(messageId, message.toJson());
    
    // Also save to shared storage so NSDC app can see it
    await SharedStorageHelper.putInBox('messages', messageId, message.toJson());
  }
}

