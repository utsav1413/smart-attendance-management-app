import 'package:flutter/material.dart';
import 'package:smart_attendance/screens/login_screen.dart';
import 'package:smart_attendance/utils/app_theme.dart';

void main() {
  runApp(const SmartAttendanceApp());
}

class SmartAttendanceApp extends StatelessWidget {
  const SmartAttendanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart Attendance',
      theme: AppTheme.darkTheme,
      home: const LoginScreen(),
    );
  }
}
