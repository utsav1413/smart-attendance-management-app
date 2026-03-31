class MeetingSession {
  final String id;
  final String title;
  final DateTime startTime;
  final double latitude;
  final double longitude;
  final int radiusInMeters;
  final int durationMinutes;

  MeetingSession({
    required this.id,
    required this.title,
    required this.startTime,
    required this.latitude,
    required this.longitude,
    this.radiusInMeters = 50,
    this.durationMinutes = 15,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'startTime': startTime.toIso8601String(),
        'latitude': latitude,
        'longitude': longitude,
        'radius': radiusInMeters,
        'duration': durationMinutes,
      };

  factory MeetingSession.fromJson(Map<String, dynamic> json) => MeetingSession(
        id: json['id'],
        title: json['title'],
        startTime: DateTime.parse(json['startTime']),
        latitude: json['latitude'],
        longitude: json['longitude'],
        radiusInMeters: json['radius'] ?? 50,
        durationMinutes: json['duration'] ?? 15,
      );

  bool get isExpired =>
      DateTime.now().difference(startTime).inMinutes > durationMinutes;
}
