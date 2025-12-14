class IncidentReport {
  final String id;
  final String incidentType;
  final int severity;
  final double latitude;
  final double longitude;
  final DateTime timestamp;
  final String? photoPath;
  final int synced;

  IncidentReport({
    required this.id,
    required this.incidentType,
    required this.severity,
    required this.latitude,
    required this.longitude,
    required this.timestamp,
    this.photoPath,
    this.synced = 0, // 0 = not synced, 1 = synced
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'incidentType': incidentType,
      'severity': severity,
      'latitude': latitude,
      'longitude': longitude,
      'timestamp': timestamp.toIso8601String(),
      'photoPath': photoPath,
      'synced': synced,
    };
  }

  factory IncidentReport.fromMap(Map<String, dynamic> map) {
    return IncidentReport(
      id: map['id'],
      incidentType: map['incidentType'],
      severity: map['severity'],
      latitude: map['latitude'],
      longitude: map['longitude'],
      timestamp: DateTime.parse(map['timestamp']),
      photoPath: map['photoPath'],
      synced: map['synced'],
    );
  }
}
