import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/database_service.dart';
import 'package:intl/intl.dart';

class InstructorAnalyticsScreen extends StatefulWidget {
  const InstructorAnalyticsScreen({super.key});

  @override
  State<InstructorAnalyticsScreen> createState() => _InstructorAnalyticsScreenState();
}

class _InstructorAnalyticsScreenState extends State<InstructorAnalyticsScreen> {
  bool isSyncing = false;

  Future<void> _simulateSync() async {
    setState(() => isSyncing = true);
    await Future.delayed(const Duration(seconds: 2));
    final records = await DatabaseService().getAttendanceRecords();
    for (var r in records) {
      await DatabaseService().markAsSynced(r['id']);
    }
    setState(() {
      isSyncing = false;
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All records synced to EduTrack Cloud!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance Analytics'),
        actions: [
          IconButton(
            icon: isSyncing 
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.cloud_upload_rounded),
            onPressed: isSyncing ? null : _simulateSync,
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: DatabaseService().getAttendanceRecords(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          final records = snapshot.data ?? [];
          if (records.isEmpty) {
            return Center(
              child: Text('No attendance records found.', 
                style: GoogleFonts.outfit(color: Colors.white54)),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSummaryCards(records),
                const SizedBox(height: 32),
                Text('Attendance Trend', 
                  style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                _buildChart(records),
                const SizedBox(height: 32),
                Text('Recent Records', 
                  style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                _buildRecordsList(records),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSummaryCards(List<Map<String, dynamic>> records) {
    return Row(
      children: [
        Expanded(
          child: _infoCard('Total Scans', records.length.toString(), Colors.blueAccent),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _infoCard('Success Rate', '98%', Colors.greenAccent),
        ),
      ],
    );
  }

  Widget _infoCard(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: GoogleFonts.outfit(fontSize: 14, color: Colors.white60)),
          const SizedBox(height: 8),
          Text(value, style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  Widget _buildChart(List<Map<String, dynamic>> records) {
    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(24),
      ),
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: records.asMap().entries.map((e) => FlSpot(e.key.toDouble(), (e.key % 5 + 2).toDouble())).toList(),
              isCurved: true,
              color: Colors.pinkAccent,
              barWidth: 4,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: Colors.pinkAccent.withOpacity(0.2),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecordsList(List<Map<String, dynamic>> records) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: records.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final record = records[index];
        final DateTime date = DateTime.parse(record['timestamp']);
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              const CircleAvatar(
                backgroundColor: Colors.indigoAccent,
                child: Icon(Icons.person, color: Colors.white),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(record['sessionTitle'] ?? 'Session', 
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text(DateFormat('MMM dd, hh:mm a').format(date), 
                      style: const TextStyle(color: Colors.white54, fontSize: 12)),
                  ],
                ),
              ),
              const Icon(Icons.check_circle, color: Colors.greenAccent, size: 20),
            ],
          ),
        );
      },
    );
  }
}
