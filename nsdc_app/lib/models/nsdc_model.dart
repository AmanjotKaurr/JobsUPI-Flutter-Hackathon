/// NSDC Model
/// Represents a National Skill Development Centre (Training Center)
/// 
/// This model stores information about training centers that onboard students
class NSDCModel {
  /// Unique identifier for the NSDC
  final String nsdcId;
  
  /// Name of the training center
  final String name;
  
  /// Location of the training center (text description)
  final String location;

  /// Constructor
  /// 
  /// [nsdcId] - Unique identifier (e.g., "NSDC001")
  /// [name] - Training center name (e.g., "Delhi Skill Center")
  /// [location] - Location description (e.g., "New Delhi, India")
  NSDCModel({
    required this.nsdcId,
    required this.name,
    required this.location,
  });

  /// Convert model to JSON for storage
  /// This helps us save the data to Hive database
  Map<String, dynamic> toJson() {
    return {
      'nsdcId': nsdcId,
      'name': name,
      'location': location,
    };
  }

  /// Create model from JSON
  /// This helps us load the data from Hive database
  factory NSDCModel.fromJson(Map<String, dynamic> json) {
    return NSDCModel(
      nsdcId: json['nsdcId'] as String,
      name: json['name'] as String,
      location: json['location'] as String,
    );
  }

  /// Create a copy of the model with optional field updates
  /// Useful when we need to update some fields
  NSDCModel copyWith({
    String? nsdcId,
    String? name,
    String? location,
  }) {
    return NSDCModel(
      nsdcId: nsdcId ?? this.nsdcId,
      name: name ?? this.name,
      location: location ?? this.location,
    );
  }
}

