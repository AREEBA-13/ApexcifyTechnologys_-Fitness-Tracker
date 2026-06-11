class ActivityLog {
  final String id;
  final DateTime timestamp;
  final String type; // steps, workout, calories, water, sleep, heartRate
  final double value;
  final String? notes;       // workout type or general notes
  final int? duration;       // workout duration in minutes
  final String? intensity;   // Low, Medium, High (workout)

  ActivityLog({
    required this.id,
    required this.timestamp,
    required this.type,
    required this.value,
    this.notes,
    this.duration,
    this.intensity,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'type': type,
      'value': value,
      'notes': notes,
      'duration': duration,
      'intensity': intensity,
    };
  }

  factory ActivityLog.fromMap(Map<String, dynamic> map) {
    return ActivityLog(
      id: map['id'] ?? '',
      timestamp: DateTime.parse(map['timestamp']),
      type: map['type'] ?? '',
      value: map['value']?.toDouble() ?? 0.0,
      notes: map['notes'],
      duration: map['duration']?.toInt(),
      intensity: map['intensity'],
    );
  }
}
