import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/session.dart';
import 'instructor_analytics.dart';

class InstructorHomeScreen extends StatefulWidget {
  const InstructorHomeScreen({super.key});

  @override
  State<InstructorHomeScreen> createState() => _InstructorHomeScreenState();
}

class _InstructorHomeScreenState extends State<InstructorHomeScreen> {
  MeetingSession? activeSession;
  bool isLoading = false;

  Future<void> _generateSession() async {
    setState(() => isLoading = true);
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      final position = await Geolocator.getCurrentPosition();
      
      final session = MeetingSession(
        id: const Uuid().v4(),
        title: 'Class Session - ${DateTime.now().hour}:${DateTime.now().minute}',
        startTime: DateTime.now(),
        latitude: position.latitude,
        longitude: position.longitude,
        durationMinutes: 10, // 10 minutes window
      );

      setState(() {
        activeSession = session;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Instructor Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart_rounded),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const InstructorAnalyticsScreen()),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (activeSession == null) ...[
              const Spacer(),
              Icon(Icons.qr_code_rounded, size: 100, color: Colors.white.withOpacity(0.1)),
              const SizedBox(height: 24),
              Text(
                'Generate a QR code for your students to mark attendance.',
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(fontSize: 16, color: Colors.white70),
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: isLoading ? null : _generateSession,
                icon: isLoading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.add_rounded),
                label: const Text('Create New Session'),
              ),
              const Spacer(),
            ] else ...[
              Text(
                activeSession!.title,
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Valid for 10 minutes',
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(color: Colors.pinkAccent),
              ),
              const SizedBox(height: 32),
              Center(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: QrImageView(
                    data: jsonEncode(activeSession!.toJson()),
                    version: QrVersions.auto,
                    size: 250.0,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () => setState(() => activeSession = null),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                child: const Text('End Session'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
