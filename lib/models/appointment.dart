class Appointment {
  final String id;
  final String patientId;
  final String doctorId;
  final DateTime scheduledDate;
  final String status;
  final String type;
  final String? reason;
  final String? priority; // Make it nullable
  final DateTime createdAt;

  Appointment({
    required this.id,
    required this.patientId,
    required this.doctorId,
    required this.scheduledDate,
    required this.status,
    required this.type,
    this.reason,
    this.priority, // No default value needed since it's nullable
    required this.createdAt,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) {
    return Appointment(
      id: json['id'],
      patientId: json['patient_id'],
      doctorId: json['doctor_id'],
      scheduledDate: DateTime.parse(json['scheduled_date']),
      status: json['status'],
      type: json['type'] ?? 'consultation',
      reason: json['reason'],
      priority: json['priority'], // Can be null
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'patient_id': patientId,
      'doctor_id': doctorId,
      'scheduled_date': scheduledDate.toIso8601String(),
      'status': status,
      'type': type,
      'reason': reason,
      'priority': priority, // Will be null if not set
    };
  }
}