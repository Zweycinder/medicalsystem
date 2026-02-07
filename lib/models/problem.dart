class Problem {
  final String id;
  final String patientId;
  final String? encounterId;
  final String problem;
  final String? diagnosisCode;
  final DateTime onsetDate;
  final String status;
  final String? notes;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  Problem({
    required this.id,
    required this.patientId,
    this.encounterId,
    required this.problem,
    this.diagnosisCode,
    required this.onsetDate,
    required this.status,
    this.notes,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Problem.fromJson(Map<String, dynamic> json) {
    return Problem(
      id: json['id'],
      patientId: json['patient_id'],
      encounterId: json['encounter_id'],
      problem: json['problem'],
      diagnosisCode: json['diagnosis_code'],
      onsetDate: DateTime.parse(json['onset_date']),
      status: json['status'],
      notes: json['notes'],
      createdBy: json['created_by'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'patient_id': patientId,
      'encounter_id': encounterId,
      'problem': problem,
      'diagnosis_code': diagnosisCode,
      'onset_date': onsetDate.toIso8601String(),
      'status': status,
      'notes': notes,
      'created_by': createdBy,
    };
  }
}