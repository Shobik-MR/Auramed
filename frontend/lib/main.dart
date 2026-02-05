import 'package:flutter/material.dart';
import 'screens/emergency_selection_screen.dart';

void main() {
  runApp(const MedoCareApp());
}

class MedoCareApp extends StatelessWidget {
  const MedoCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MedoCare',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        primaryColor: const Color(0xFF1aa3a3),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1aa3a3),
        ),
        useMaterial3: true,
      ),
      home: const EmergencySelectionScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}