import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../models/session.dart';
import '../services/database_service.dart';

class StudentHomeScreen extends StatefulWidget {
  const StudentHomeScreen({super.key});

  @override
  State<StudentHomeScreen> createState() => _StudentHomeScreenState();
}

class _StudentHomeScreenState extends State<StudentHomeScreen> {
  bool isScanning = false;
  bool isVerifying = false;

  Future<void> _processScan(BarcodeCapture capture) async {
    if (isVerifying) return;
    setState(() => isVerifying = true);

    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isNotEmpty) {
      final String? rawData = barcodes.first.rawValue;
      if (rawData != null) {
        try {
          final session = MeetingSession.fromJson(jsonDecode(rawData));
          
          // 1. Time Validation
          if (session.isExpired) {
            _showError('Session has expired.');
            return;
          }

          // 2. GPS Validation
          final position = await Geolocator.getCurrentPosition();
          final distance = Geolocator.distanceBetween(
            position.latitude,
            position.longitude,
            session.latitude,
            session.longitude,
          );

          if (distance > session.radiusInMeters) {
            _showError('Outside of session range (${distance.toInt()}m away from location).');
            return;
          }

          // 3. Attendance Success & Local Persistence
          await DatabaseService().saveAttendance(session);
          _showSuccess(session.title);
        } catch (e) {
          _showError('Invalid QR Code.');
        }
      }
    }
    setState(() => isVerifying = false);
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
    setState(() {
      isVerifying = false;
      isScanning = false;
    });
  }

  void _showSuccess(String title) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Icon(Icons.check_circle_rounded, color: Colors.green, size: 64),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Success!', style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Attendance marked for $title', textAlign: TextAlign.center),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                isScanning = false;
                isVerifying = false;
              });
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mark Attendance')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Spacer(),
            if (!isScanning) ...[
              Icon(Icons.camera_alt_rounded, size: 100, color: Colors.white12),
              const SizedBox(height: 24),
              Text(
                'Scan the instructor\'s QR code within the session window.',
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(fontSize: 16, color: Colors.white70),
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: () => setState(() => isScanning = true),
                icon: const Icon(Icons.qr_code_scanner_rounded),
                label: const Text('Start Scanning'),
              ),
            ] else ...[
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(32),
                    border: Border.all(color: Colors.pinkAccent, width: 2),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    children: [
                      MobileScanner(
                        onDetect: _processScan,
                        fit: BoxFit.cover,
                      ),
                      if (isVerifying)
                        Container(
                          color: Colors.black54,
                          child: const Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CircularProgressIndicator(),
                                SizedBox(height: 16),
                                Text('Verifying Location...'),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              TextButton(
                onPressed: () => setState(() => isScanning = false),
                child: const Text('Cancel'),
              ),
            ],
            const Spacer(),
          ],
        ),
      ),
    );
  }
}
