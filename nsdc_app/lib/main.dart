import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/nsdc_provider.dart';
import 'screens/initialization_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NSDCApp());
}

class NSDCApp extends StatelessWidget {
  const NSDCApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => NSDCProvider(),
      child: MaterialApp(
        title: 'NSDC Admin Portal',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF6750A4),
            brightness: Brightness.light,
          ),
          appBarTheme: const AppBarTheme(
            centerTitle: true,
            elevation: 0,
          ),
          cardTheme: CardThemeData(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        home: const InitializationScreen(),
      ),
    );
  }
}

