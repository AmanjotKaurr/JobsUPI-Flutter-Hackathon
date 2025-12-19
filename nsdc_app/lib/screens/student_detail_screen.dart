import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/nsdc_provider.dart';
import '../models/student_model.dart';
import 'chat_screen.dart';

/// Student Detail Screen
/// 
/// Shows detailed information about a student
/// Includes a button to start chatting with the student
class StudentDetailScreen extends StatelessWidget {
  final StudentModel student;

  const StudentDetailScreen({
    super.key,
    required this.student,
  });

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<NSDCProvider>(context);
    final isRegistered = student.isRegistered;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Details'),
      ),
      
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Student Profile Card
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    // Avatar
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: isRegistered
                            ? Colors.green[100]
                            : Colors.orange[100],
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.person,
                        size: 60,
                        color: isRegistered
                            ? Colors.green[700]
                            : Colors.orange[700],
                      ),
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Name
                    Text(
                      student.fullName,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    
                    const SizedBox(height: 8),
                    
                    // Status Badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isRegistered
                            ? Colors.green[50]
                            : Colors.orange[50],
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isRegistered
                              ? Colors.green[300]!
                              : Colors.orange[300]!,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isRegistered ? Icons.check_circle : Icons.pending,
                            size: 20,
                            color: isRegistered
                                ? Colors.green[700]
                                : Colors.orange[700],
                          ),
                          const SizedBox(width: 8),
                          Text(
                            isRegistered ? 'Registered' : 'Not Registered',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: isRegistered
                                  ? Colors.green[700]
                                  : Colors.orange[700],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Student Information
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Information',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    
                    const SizedBox(height: 20),
                    
                    _buildInfoRow(
                      context,
                      Icons.person,
                      'Full Name',
                      student.fullName,
                    ),
                    
                    const Divider(height: 32),
                    
                    _buildInfoRow(
                      context,
                      Icons.phone,
                      'Phone Number',
                      student.phoneNumber,
                    ),
                    
                    if (isRegistered && student.registeredAt != null) ...[
                      const Divider(height: 32),
                      _buildInfoRow(
                        context,
                        Icons.calendar_today,
                        'Registered At',
                        DateFormat('MMMM dd, yyyy • hh:mm a').format(
                          student.registeredAt!,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Chat Button
            FilledButton.icon(
              onPressed: () async {
                // Select student and navigate to chat
                await provider.selectStudent(student.phoneNumber);
                if (context.mounted) {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ChatScreen(
                        studentPhone: student.phoneNumber,
                        studentName: student.fullName,
                      ),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.chat_bubble_outline),
              label: const Text(
                'Chat with Student',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build an information row
  Widget _buildInfoRow(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: Theme.of(context).colorScheme.primary,
          size: 24,
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

