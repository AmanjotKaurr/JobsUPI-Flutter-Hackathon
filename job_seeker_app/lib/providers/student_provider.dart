import 'package:flutter/foundation.dart';
import '../models/nsdc_model.dart';
import '../models/student_model.dart';
import '../models/message_model.dart';
import '../models/job_model.dart';
import '../repositories/data_repository.dart';
import '../utils/shared_storage_helper.dart';

/// Student Provider
/// 
/// This manages the state for the Job Seeker app
/// It handles:
/// - Current logged-in student
/// - Job listings
/// - Messages and chat with NSDC
/// 
/// Uses Provider pattern for state management
class StudentProvider with ChangeNotifier {
  final DataRepository _repository = DataRepository();

  // Current logged-in student
  StudentModel? _currentStudent;
  StudentModel? get currentStudent => _currentStudent;
  bool get isLoggedIn => _currentStudent != null;

  // List of available jobs
  List<JobModel> _jobs = [];
  List<JobModel> get jobs => _jobs;

  // Messages for current chat
  List<MessageModel> _messages = [];
  List<MessageModel> get messages => _messages;

  // Currently selected NSDC for chat
  String? _selectedNSDCId;
  String? get selectedNSDCId => _selectedNSDCId;

  /// Initialize the repository
  Future<void> init() async {
    await _repository.init();
    _loadJobs();
  }

  /// Register a new student
  /// Returns true if successful, throws exception if phone already exists
  Future<void> registerStudent({
    required String fullName,
    required String phoneNumber,
    required String nsdcId,
  }) async {
    // Check if phone number already exists
    final existing = _repository.getStudentByPhone(phoneNumber);
    if (existing != null) {
      throw Exception('This phone number is already registered. Please use a different number.');
    }

    // Register the student
    final student = await _repository.registerStudent(
      fullName: fullName,
      phoneNumber: phoneNumber,
      nsdcId: nsdcId,
    );

    // Set as current student
    _currentStudent = student;
    _repository.setCurrentStudent(student);
    notifyListeners();
  }

  /// Login as a student (by phone number)
  /// In a real app, this would verify credentials
  void login(StudentModel student) {
    _currentStudent = student;
    _repository.setCurrentStudent(student);
    notifyListeners();
  }

  /// Mark current student as registered (when they apply for a job)
  /// Updates the student profile and syncs to shared storage
  Future<void> markAsRegistered() async {
    if (_currentStudent == null || _currentStudent!.isRegistered) {
      return; // Already registered or no student
    }
    
    // Update student with registration timestamp
    final updatedStudent = _currentStudent!.copyWith(
      registeredAt: DateTime.now(),
    );
    
    // Update in repository (which will sync to shared storage)
    await _repository.updateStudent(updatedStudent);
    
    // Update current student
    _currentStudent = updatedStudent;
    _repository.setCurrentStudent(updatedStudent);
    notifyListeners();
    
    print('✅✅✅ Student marked as registered: ${updatedStudent.fullName}');
  }

  /// Logout
  void logout() {
    _currentStudent = null;
    _selectedNSDCId = null;
    _messages = [];
    notifyListeners();
  }

  /// Load all available jobs
  void _loadJobs() {
    _jobs = _repository.getAllJobs();
    notifyListeners();
  }

  /// Get all NSDCs (for registration dropdown)
  List<NSDCModel> getAllNSDCs() {
    return _repository.getAllNSDCs();
  }

  /// Get NSDC by ID
  NSDCModel? getNSDCById(String nsdcId) {
    return _repository.getNSDCById(nsdcId);
  }

  /// Select NSDC for chat
  Future<void> selectNSDC(String nsdcId) async {
    _selectedNSDCId = nsdcId;
    await _loadMessages();
    notifyListeners();
  }

  /// Load messages for the selected NSDC
  /// Also reads from shared storage to get messages from NSDC app
  Future<void> _loadMessages() async {
    if (_currentStudent == null || _selectedNSDCId == null) return;
    
    // Get messages from local Hive
    final localMessages = _repository.getMessages(
      _currentStudent!.phoneNumber,
      _selectedNSDCId!,
    );
    
    // Also read from shared storage (messages from NSDC app)
    final messages = <MessageModel>[];
    messages.addAll(localMessages);
    
    try {
      print('📖 Reading shared messages for Student: ${_currentStudent!.phoneNumber}, NSDC: $_selectedNSDCId');
      final sharedKeys = await SharedStorageHelper.getBoxKeys('messages');
      print('Found ${sharedKeys.length} messages in shared storage');
      
      for (final key in sharedKeys) {
        try {
          final data = await SharedStorageHelper.getFromBox('messages', key);
          if (data != null) {
            final message = MessageModel.fromJson(data);
            
            // Filter messages for this conversation
            if ((message.from == _currentStudent!.phoneNumber && message.to == _selectedNSDCId) ||
                (message.from == _selectedNSDCId && message.to == _currentStudent!.phoneNumber)) {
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
    
    // Sort by timestamp
    messages.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    _messages = messages;
    notifyListeners();
  }

  /// Send a message to the selected NSDC
  Future<void> sendMessage(String text) async {
    if (_currentStudent == null || _selectedNSDCId == null) return;
    if (text.trim().isEmpty) return;

    await _repository.sendMessage(
      studentPhone: _currentStudent!.phoneNumber,
      nsdcId: _selectedNSDCId!,
      text: text.trim(),
    );

    // Reload messages to show the new one
    await _loadMessages();
  }

  /// Refresh messages (useful for polling)
  Future<void> refreshMessages() async {
    await _loadMessages();
  }
}

