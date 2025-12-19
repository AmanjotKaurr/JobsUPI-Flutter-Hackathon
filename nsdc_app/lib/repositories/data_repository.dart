import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../models/nsdc_model.dart';
import '../models/student_model.dart';
import '../models/message_model.dart';
import '../utils/shared_storage_helper.dart';

/// Data Repository
/// 
/// This class handles all data operations using Hive (local database)
/// It manages NSDCs, Students, and Messages
/// 
/// Think of this as the "database manager" for the NSDC app
class DataRepository {
  // Hive box names - these are like database tables
  static const String _nsdcBoxName = 'nsdcs';
  static const String _studentBoxName = 'students';
  static const String _messageBoxName = 'messages';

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
  /// This creates some default NSDCs and students
  Future<void> _initializeSampleData() async {
    final nsdcBox = Hive.box(_nsdcBoxName);
    final studentBox = Hive.box(_studentBoxName);

    // Only add sample data if boxes are empty
    if (nsdcBox.isEmpty) {
      // Create sample NSDCs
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

    // Add sample students if box is empty
    if (studentBox.isEmpty) {
      final students = [
        StudentModel(
          studentId: 'STU001',
          fullName: 'Rajesh Kumar',
          phoneNumber: '+919876543210',
          nsdcId: 'NSDC001',
        ),
        StudentModel(
          studentId: 'STU002',
          fullName: 'Priya Sharma',
          phoneNumber: '+919876543211',
          nsdcId: 'NSDC001',
        ),
        StudentModel(
          studentId: 'STU003',
          fullName: 'Amit Patel',
          phoneNumber: '+919876543212',
          nsdcId: 'NSDC002',
        ),
      ];

      // Save students to Hive
      for (final student in students) {
        await studentBox.put(student.studentId, student.toJson());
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

  /// Get all students for a specific NSDC
  /// PRIORITIZES shared storage (real-time data from Job Seeker app)
  /// Only uses local Hive as fallback for sample data
  Future<List<StudentModel>> getStudentsByNSDC(String nsdcId) async {
    final students = <StudentModel>[];
    final studentMap = <String, StudentModel>{}; // Use map to avoid duplicates
    
    // FIRST: Read from shared storage (REAL-TIME DATA from Job Seeker app)
    // This is the primary source of truth for registered students
    try {
      print('📖 [REAL-TIME] Reading shared students for NSDC: $nsdcId');
      final sharedKeys = await SharedStorageHelper.getBoxKeys('students');
      print('📊 Found ${sharedKeys.length} students in shared storage');
      
      for (final key in sharedKeys) {
        try {
          final data = await SharedStorageHelper.getFromBox('students', key);
          if (data != null) {
            final student = StudentModel.fromJson(data);
            print('  📝 Student: ${student.fullName}, NSDC: ${student.nsdcId}, Registered: ${student.isRegistered}');
            
            if (student.nsdcId == nsdcId) {
              // Use studentId as key to avoid duplicates
              studentMap[student.studentId] = student;
              print('  ✅ Added to real-time list: ${student.fullName}');
            }
          }
        } catch (e) {
          print('❌ Error reading student $key: $e');
        }
      }
      print('✅ Real-time students count: ${studentMap.length}');
    } catch (e) {
      print('❌❌❌ Error reading shared students: $e');
      print('Stack trace: ${StackTrace.current}');
    }
    
    // SECOND: Only add local Hive students if they're NOT in shared storage
    // This prevents duplicate sample data from showing
    try {
      final box = Hive.box(_studentBoxName);
      print('📦 Checking local Hive for additional students...');
      
      for (final key in box.keys) {
        final data = box.get(key);
        if (data != null) {
          final jsonData = Map<String, dynamic>.from(data as Map);
          final student = StudentModel.fromJson(jsonData);
          
          if (student.nsdcId == nsdcId) {
            // Only add if NOT already in shared storage (avoid duplicates)
            if (!studentMap.containsKey(student.studentId)) {
              studentMap[student.studentId] = student;
              print('  📦 Added from local Hive: ${student.fullName}');
            } else {
              print('  ⏭️  Skipped (already in shared storage): ${student.fullName}');
            }
          }
        }
      }
    } catch (e) {
      print('⚠️ Error reading local Hive: $e');
    }
    
    // Convert map to list
    students.addAll(studentMap.values);
    
    // Sort by name for better UI
    students.sort((a, b) => a.fullName.compareTo(b.fullName));
    
    print('🎯 TOTAL students for NSDC $nsdcId: ${students.length}');
    for (final student in students) {
      print('   - ${student.fullName} (${student.isRegistered ? "Registered" : "Not Registered"})');
    }
    
    return students;
  }

  /// Get student by phone number
  /// This is used to check if a student has registered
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

  /// Update student registration status
  /// When a student registers, we update their registeredAt timestamp
  Future<void> updateStudentRegistration(String phoneNumber, DateTime registeredAt) async {
    final box = Hive.box(_studentBoxName);
    
    // Find the student
    for (final key in box.keys) {
      final data = box.get(key);
      if (data != null) {
        final jsonData = Map<String, dynamic>.from(data as Map);
        final student = StudentModel.fromJson(jsonData);
        
        if (student.phoneNumber == phoneNumber) {
          // Update registration timestamp
          final updatedStudent = student.copyWith(registeredAt: registeredAt);
          await box.put(key, updatedStudent.toJson());
          break;
        }
      }
    }
  }

  /// Add a new student (when NSDC uploads student list)
  Future<void> addStudent(StudentModel student) async {
    final box = Hive.box(_studentBoxName);
    await box.put(student.studentId, student.toJson());
  }

  // ==================== Message Operations ====================

  /// Get all messages between NSDC and a student
  /// Also reads from shared storage to get messages from Job Seeker app
  Future<List<MessageModel>> getMessages(String nsdcId, String studentPhone) async {
    final messages = <MessageModel>[];
    
    // First, get messages from local Hive box
    final box = Hive.box(_messageBoxName);
    for (final key in box.keys) {
      final data = box.get(key);
      if (data != null) {
        final jsonData = Map<String, dynamic>.from(data as Map);
        final message = MessageModel.fromJson(jsonData);
        
        // Filter messages for this conversation
        if ((message.from == nsdcId && message.to == studentPhone) ||
            (message.from == studentPhone && message.to == nsdcId)) {
          messages.add(message);
        }
      }
    }
    
    // Also read from shared storage (messages from Job Seeker app)
    try {
      print('📖 Reading shared messages for NSDC: $nsdcId, Student: $studentPhone');
      final sharedKeys = await SharedStorageHelper.getBoxKeys('messages');
      print('Found ${sharedKeys.length} messages in shared storage');
      
      for (final key in sharedKeys) {
        try {
          final data = await SharedStorageHelper.getFromBox('messages', key);
          if (data != null) {
            final message = MessageModel.fromJson(data);
            
            // Filter messages for this conversation
            if ((message.from == nsdcId && message.to == studentPhone) ||
                (message.from == studentPhone && message.to == nsdcId)) {
              // Only add if not already in list (avoid duplicates)
              if (!messages.any((m) => m.messageId == message.messageId)) {
                messages.add(message);
                print('  ✅ Added message: ${message.text.substring(0, message.text.length > 20 ? 20 : message.text.length)}...');
              }
            }
          }
        } catch (e) {
          print('Error reading message $key: $e');
        }
      }
      print('Total messages after reading shared: ${messages.length}');
    } catch (e) {
      print('❌ Error reading shared messages: $e');
    }
    
    // Sort by timestamp (oldest first)
    messages.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    return messages;
  }

  /// Send a message from NSDC to student
  Future<void> sendMessage({
    required String nsdcId,
    required String studentPhone,
    required String text,
  }) async {
    final box = Hive.box(_messageBoxName);
    final messageId = 'MSG_${DateTime.now().millisecondsSinceEpoch}';
    
    final message = MessageModel(
      messageId: messageId,
      from: nsdcId,
      to: studentPhone,
      text: text,
      timestamp: DateTime.now(),
    );
    
    await box.put(messageId, message.toJson());
    
    // Also save to shared storage so Job Seeker app can see it
    await SharedStorageHelper.putInBox('messages', messageId, message.toJson());
  }

  /// Get all conversations for an NSDC
  /// Returns a map of student phone -> last message
  Map<String, MessageModel> getConversations(String nsdcId) {
    final box = Hive.box(_messageBoxName);
    final conversations = <String, MessageModel>{};
    
    // Find all unique students this NSDC has chatted with
    for (final key in box.keys) {
      final data = box.get(key);
      if (data != null) {
        final jsonData = Map<String, dynamic>.from(data as Map);
        final message = MessageModel.fromJson(jsonData);
        
        String? studentPhone;
        if (message.from == nsdcId) {
          studentPhone = message.to;
        } else if (message.to == nsdcId) {
          studentPhone = message.from;
        }
        
        if (studentPhone != null) {
          // Keep only the latest message for each student
          if (!conversations.containsKey(studentPhone) ||
              message.timestamp.isAfter(conversations[studentPhone]!.timestamp)) {
            conversations[studentPhone] = message;
          }
        }
      }
    }
    
    return conversations;
  }
}

