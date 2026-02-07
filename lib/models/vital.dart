class Vital {
  final String id;
  final String encounterId;
  final String takenBy;
  final int? bloodPressureSystolic;
  final int? bloodPressureDiastolic;
  final int? heartRate;
  final int? respiratoryRate;
  final double? temperature;
  final double? oxygenSaturation;
  final double? height;
  final double? weight;
  final double? bmi;
  final String? notes;
  final DateTime takenAt;

  Vital({
    required this.id,
    required this.encounterId,
    required this.takenBy,
    this.bloodPressureSystolic,
    this.bloodPressureDiastolic,
    this.heartRate,
    this.respiratoryRate,
    this.temperature,
    this.oxygenSaturation,
    this.height,
    this.weight,
    this.bmi,
    this.notes,
    required this.takenAt,
  });

  factory Vital.fromJson(Map<String, dynamic> json) {
    return Vital(
      id: json['id'],
      encounterId: json['encounter_id'],
      takenBy: json['taken_by'],
      bloodPressureSystolic: json['blood_pressure_systolic'],
      bloodPressureDiastolic: json['blood_pressure_diastolic'],
      heartRate: json['heart_rate'],
      respiratoryRate: json['respiratory_rate'],
      temperature: json['temperature'] != null ? double.parse(json['temperature'].toString()) : null,
      oxygenSaturation: json['oxygen_saturation'] != null ? double.parse(json['oxygen_saturation'].toString()) : null,
      height: json['height'] != null ? double.parse(json['height'].toString()) : null,
      weight: json['weight'] != null ? double.parse(json['weight'].toString()) : null,
      bmi: json['bmi'] != null ? double.parse(json['bmi'].toString()) : null,
      notes: json['notes'],
      takenAt: DateTime.parse(json['taken_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'encounter_id': encounterId,
      'taken_by': takenBy,
      'blood_pressure_systolic': bloodPressureSystolic,
      'blood_pressure_diastolic': bloodPressureDiastolic,
      'heart_rate': heartRate,
      'respiratory_rate': respiratoryRate,
      'temperature': temperature,
      'oxygen_saturation': oxygenSaturation,
      'height': height,
      'weight': weight,
      'bmi': bmi,
      'notes': notes,
    };
  }

  String get bloodPressure {
    if (bloodPressureSystolic != null && bloodPressureDiastolic != null) {
      return '$bloodPressureSystolic/$bloodPressureDiastolic';
    }
    return '--/--';
  }
}