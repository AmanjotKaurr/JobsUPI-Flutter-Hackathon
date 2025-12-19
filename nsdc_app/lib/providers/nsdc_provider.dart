import 'package:flutter/foundation.dart';
import '../models/nsdc_model.dart';
import '../models/student_model.dart';
import '../models/message_model.dart';
import '../repositories/data_repository.dart';

/// NSDC Provider
/// 
/// This manages the state for the NSDC app
/// It handles:
/// - Current logged-in NSDC
/// - Student list for the NSDC
/// - Messages and chat functionality
/// 
/// Uses Provider pattern for state management
class NSDCProvider with ChangeNotifier {
  final DataRepository _repository = DataRepository();

  // Current logged-in NSDC
  NSDCModel? _currentNSDC;
  NSDCModel? get currentNSDC => _currentNSDC;

  // List of students for current NSDC
  List<StudentModel> _students = [];
  List<StudentModel> get students => _students;

  // Messages for current chat
  List<MessageModel> _messages = [];
  List<MessageModel> get messages => _messages;

  // Currently selected student for chat
  String? _selectedStudentPhone;
  String? get selectedStudentPhone => _selectedStudentPhone;

  /// Initialize the repository
  Future<void> init() async {
    await _repository.init();
  }

  /// Login as an NSDC
  /// Simply selects an NSDC from the list
  Future<void> login(NSDCModel nsdc) async {
    _currentNSDC = nsdc;
    await _loadStudents();
    notifyListeners();
  }

  /// Load all students for the current NSDC
  Future<void> _loadStudents() async {
    if (_currentNSDC == null) return;
    
    _students = await _repository.getStudentsByNSDC(_currentNSDC!.nsdcId);
    notifyListeners();
  }

  /// Refresh student list
  /// Call this after a student registers to update the list
  Future<void> refreshStudents() async {
    await _loadStudents();
  }

  /// Select a student for chat
  Future<void> selectStudent(String studentPhone) async {
    _selectedStudentPhone = studentPhone;
    await _loadMessages();
    notifyListeners();
  }

  /// Load messages for the selected student
  Future<void> _loadMessages() async {
    if (_currentNSDC == null || _selectedStudentPhone == null) return;
    
    _messages = await _repository.getMessages(
      _currentNSDC!.nsdcId,
      _selectedStudentPhone!,
    );
    notifyListeners();
  }

  /// Send a message to the selected student
  Future<void> sendMessage(String text) async {
    if (_currentNSDC == null || _selectedStudentPhone == null) return;
    if (text.trim().isEmpty) return;

    await _repository.sendMessage(
      nsdcId: _currentNSDC!.nsdcId,
      studentPhone: _selectedStudentPhone!,
      text: text.trim(),
    );

    // Reload messages to show the new one
    await _loadMessages();
  }

  /// Get all NSDCs (for login dropdown)
  List<NSDCModel> getAllNSDCs() {
    return _repository.getAllNSDCs();
  }

  /// Get student by phone number
  StudentModel? getStudentByPhone(String phoneNumber) {
    return _students.firstWhere(
      (student) => student.phoneNumber == phoneNumber,
      orElse: () => throw Exception('Student not found'),
    );
  }
}

