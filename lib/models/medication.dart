class Medication {
  final String id;
  final String patientId;
  final String? encounterId;
  final String drugName;
  final String dosage;
  final String frequency;
  final String? route;
  final DateTime startDate;
  final DateTime? endDate;
  final String status;
  final String prescriberId;
  final String? notes;
  final DateTime createdAt;

  Medication({
    required this.id,
    required this.patientId,
    this.encounterId,
    required this.drugName,
    required this.dosage,
    required this.frequency,
    this.route,
    required this.startDate,
    this.endDate,
    required this.status,
    required this.prescriberId,
    this.notes,
    required this.createdAt,
  });

  factory Medication.fromJson(Map<String, dynamic> json) {
    return Medication(
      id: json['id'],
      patientId: json['patient_id'],
      encounterId: json['encounter_id'],
      drugName: json['drug_name'],
      dosage: json['dosage'],
      frequency: json['frequency'],
      route: json['route'],
      startDate: DateTime.parse(json['start_date']),
      endDate: json['end_date'] != null ? DateTime.parse(json['end_date']) : null,
      status: json['status'],
      prescriberId: json['prescriber_id'],
      notes: json['notes'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'patient_id': patientId,
      'encounter_id': encounterId,
      'drug_name': drugName,
      'dosage': dosage,
      'frequency': frequency,
      'route': route,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate?.toIso8601String(),
      'status': status,
      'prescriber_id': prescriberId,
      'notes': notes,
    };
  }
}