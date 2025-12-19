/// Message Model
/// Represents a chat message between NSDC and Student
/// 
/// This model stores chat messages for communication between
/// training centers and their students
class MessageModel {
  /// Unique identifier for the message
  final String messageId;
  
  /// Sender identifier - can be nsdcId or phoneNumber
  /// This tells us who sent the message
  final String from;
  
  /// Recipient identifier - can be nsdcId or phoneNumber
  /// This tells us who should receive the message
  final String to;
  
  /// The actual message text content
  final String text;
  
  /// When the message was sent
  final DateTime timestamp;

  /// Constructor
  /// 
  /// [messageId] - Unique identifier (e.g., "MSG001")
  /// [from] - Sender (nsdcId like "NSDC001" or phoneNumber like "+919876543210")
  /// [to] - Recipient
  /// [text] - Message content
  /// [timestamp] - When message was sent
  MessageModel({
    required this.messageId,
    required this.from,
    required this.to,
    required this.text,
    required this.timestamp,
  });

  /// Check if message is from NSDC
  /// NSDC IDs typically start with "NSDC"
  bool get isFromNSDC => from.startsWith('NSDC');

  /// Check if message is from Student
  /// Student identifiers are phone numbers
  bool get isFromStudent => !isFromNSDC;

  /// Convert model to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'messageId': messageId,
      'from': from,
      'to': to,
      'text': text,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  /// Create model from JSON
  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      messageId: json['messageId'] as String,
      from: json['from'] as String,
      to: json['to'] as String,
      text: json['text'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }
}

