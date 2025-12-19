// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:job_seeker_app/main.dart';
import 'package:job_seeker_app/providers/student_provider.dart';

void main() {
  testWidgets('Job Seeker App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => StudentProvider(),
        child: const JobSeekerApp(),
      ),
    );

    // Verify that the app loads (initialization screen should be present)
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
