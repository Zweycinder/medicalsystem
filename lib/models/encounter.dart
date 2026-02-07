class Encounter {
  final String id;
  final String patientId;
  final String providerId;
  final String? appointmentId;
  final DateTime encounterDate;
  final String type;
  final String chiefComplaint;
  final String? subjective;
  final String? objective;
  final String? assessment;
  final String? plan;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  Encounter({
    required this.id,
    required this.patientId,
    required this.providerId,
    this.appointmentId,
    required this.encounterDate,
    required this.type,
    required this.chiefComplaint,
    this.subjective,
    this.objective,
    this.assessment,
    this.plan,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Encounter.fromJson(Map<String, dynamic> json) {
    return Encounter(
      id: json['id'],
      patientId: json['patient_id'],
      providerId: json['provider_id'],
      appointmentId: json['appointment_id'],
      encounterDate: DateTime.parse(json['encounter_date']),
      type: json['type'],
      chiefComplaint: json['chief_complaint'],
      subjective: json['subjective'],
      objective: json['objective'],
      assessment: json['assessment'],
      plan: json['plan'],
      status: json['status'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'patient_id': patientId,
      'provider_id': providerId,
      'appointment_id': appointmentId,
      'encounter_date': encounterDate.toIso8601String(),
      'type': type,
      'chief_complaint': chiefComplaint,
      'subjective': subjective,
      'objective': objective,
      'assessment': assessment,
      'plan': plan,
      'status': status,
    };
  }
}