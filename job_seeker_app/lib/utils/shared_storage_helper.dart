import 'dart:io';
import 'dart:convert';
import 'package:path_provider/path_provider.dart';

/// Shared Storage Helper
/// 
/// This helper class manages shared data storage between both apps
/// Uses a shared file in external storage that both apps can access
class SharedStorageHelper {
  static const String _sharedFileName = 'jobsupi_shared_data.json';
  static File? _sharedFile;
  
  /// Get the shared file path
  /// Uses a consistent shared directory path that both apps can access
  /// For Android, tries multiple locations to find one that works
  static Future<File> _getSharedFile() async {
    // Don't cache - always get fresh file to ensure we're reading latest
    _sharedFile = null;
    
    try {
      if (Platform.isAndroid) {
        // Use a hardcoded shared path that both apps will use
        // This ensures both apps access the exact same file
        final sharedPath = '/storage/emulated/0/Download/jobsupi_shared_data.json';
        
        try {
          final file = File(sharedPath);
          final dir = file.parent;
          
          // Ensure directory exists
          if (!await dir.exists()) {
            try {
              await dir.create(recursive: true);
              print('✅ Created directory: ${dir.path}');
            } catch (e) {
              print('❌ Cannot create directory ${dir.path}: $e');
              // Try alternative path
              return await _getFallbackFile();
            }
          }
          
          // Ensure file exists
          if (!await file.exists()) {
            try {
              await file.create(recursive: true);
              await file.writeAsString('{}');
              print('✅ Created shared file: ${file.path}');
            } catch (e) {
              print('❌ Cannot create file ${file.path}: $e');
              return await _getFallbackFile();
            }
          }
          
          // Test write/read access
          try {
            final testData = '{"test": "access"}';
            await file.writeAsString(testData);
            final readBack = await file.readAsString();
            if (readBack == testData) {
              // Restore empty file
              await file.writeAsString('{}');
              _sharedFile = file;
              print('✅✅✅ JOB SEEKER APP - Using shared file: ${file.path}');
              return file;
            }
          } catch (e) {
            print('❌ Cannot read/write to ${file.path}: $e');
            return await _getFallbackFile();
          }
        } catch (e) {
          print('❌ Error with shared path $sharedPath: $e');
          return await _getFallbackFile();
        }
      }
      
      // iOS or other platforms fallback
      final appDir = await getApplicationDocumentsDirectory();
      _sharedFile = File('${appDir.path}/$_sharedFileName');
      if (!await _sharedFile!.exists()) {
        await _sharedFile!.create(recursive: true);
        await _sharedFile!.writeAsString('{}');
      }
      return _sharedFile!;
    } catch (e) {
      print('❌ Error getting shared file: $e');
      return await _getFallbackFile();
    }
  }
  
  /// Get fallback file (app's own directory - won't be shared)
  static Future<File> _getFallbackFile() async {
    print('⚠️ Using fallback file (NOT SHARED)');
    final directory = await getExternalStorageDirectory();
    if (directory != null) {
      final file = File('${directory.path}/$_sharedFileName');
      _sharedFile = file;
      if (!await file.exists()) {
        await file.create(recursive: true);
        await file.writeAsString('{}');
      }
      print('Using app directory: ${file.path}');
      return file;
    }
    
    // Last resort
    final appDir = await getApplicationDocumentsDirectory();
    _sharedFile = File('${appDir.path}/$_sharedFileName');
    if (!await _sharedFile!.exists()) {
      await _sharedFile!.create(recursive: true);
      await _sharedFile!.writeAsString('{}');
    }
    return _sharedFile!;
  }
  
  
  /// Read all data from shared file
  /// Always reads fresh from disk (no caching)
  static Future<Map<String, dynamic>> readAll() async {
    try {
      // Force fresh file read - don't use cached file
      _sharedFile = null;
      final file = await _getSharedFile();
      print('📖 Reading from: ${file.path}');
      final content = await file.readAsString();
      print('📄 File size: ${content.length} bytes');
      if (content.isEmpty) {
        print('⚠️ File is empty');
        return {};
      }
      final data = jsonDecode(content) as Map<String, dynamic>;
      print('✅ Parsed ${data.length} top-level keys: ${data.keys.toList()}');
      return data;
    } catch (e) {
      print('❌ Error reading shared file: $e');
      return {};
    }
  }
  
  /// Write data to shared file
  static Future<void> writeAll(Map<String, dynamic> data) async {
    try {
      _sharedFile = null; // Force fresh file
      final file = await _getSharedFile();
      final jsonString = jsonEncode(data);
      print('💾 Writing ${jsonString.length} bytes to ${file.path}');
      await file.writeAsString(jsonString);
      print('✅✅✅ Successfully wrote to shared file');
      
      // Verify write
      final verify = await file.readAsString();
      if (verify == jsonString) {
        print('✅ Write verification successful');
      } else {
        print('⚠️ Write verification: content differs (expected ${jsonString.length} bytes, got ${verify.length} bytes)');
      }
    } catch (e) {
      print('❌❌❌ Error writing shared file: $e');
      rethrow;
    }
  }
  
  /// Read a specific box (like Hive box)
  static Future<Map<String, dynamic>> readBox(String boxName) async {
    final allData = await readAll();
    return allData[boxName] as Map<String, dynamic>? ?? {};
  }
  
  /// Write to a specific box
  static Future<void> writeBox(String boxName, Map<String, dynamic> boxData) async {
    final allData = await readAll();
    allData[boxName] = boxData;
    await writeAll(allData);
  }
  
  /// Add/Update an item in a box
  static Future<void> putInBox(String boxName, String key, Map<String, dynamic> value) async {
    try {
      print('📝 putInBox: Writing $key to $boxName');
      final boxData = await readBox(boxName);
      print('📦 Current box has ${boxData.length} items');
      boxData[key] = value;
      print('📦 After adding, box will have ${boxData.length} items');
      await writeBox(boxName, boxData);
      print('✅✅✅ Successfully saved $key to $boxName in shared storage');
      
      // Verify it was written
      final verify = await getFromBox(boxName, key);
      if (verify != null) {
        print('✅ Verification: $key exists in shared storage');
      } else {
        print('❌ Verification failed: $key NOT found in shared storage');
      }
    } catch (e) {
      print('❌❌❌ Error putting in box: $e');
      rethrow; // Re-throw so we know if it failed
    }
  }
  
  /// Get an item from a box
  static Future<Map<String, dynamic>?> getFromBox(String boxName, String key) async {
    final boxData = await readBox(boxName);
    return boxData[key] as Map<String, dynamic>?;
  }
  
  /// Get all keys from a box
  static Future<List<String>> getBoxKeys(String boxName) async {
    final boxData = await readBox(boxName);
    return boxData.keys.toList();
  }
}
