import 'package:medicalfinalproject/services/supabase_service.dart';

import '../models/medication.dart';

class MedicationService {
  final _supabase = SupabaseService().client;

  Future<List<Medication>> getMedicationsByPatient(String patientId) async {
    final response = await _supabase
        .from('medications')
        .select()
        .eq('patient_id', patientId)
        .order('created_at', ascending: false);

    return (response as List).map((json) => Medication.fromJson(json)).toList();
  }

  Future<void> addMedication(Medication medication) async {
    await _supabase
        .from('medications')
        .insert(medication.toJson());
  }

  Future<void> updateMedication(String id, Map<String, dynamic> updates) async {
    await _supabase
        .from('medications')
        .update(updates)
        .eq('id', id);
  }

  Future<void> discontinueMedication(String id) async {
    await _supabase
        .from('medications')
        .update({
      'status': 'completed',
      'end_date': DateTime.now().toIso8601String(),
    })
        .eq('id', id);
  }

  Future<void> deleteMedication(String id) async {
    await _supabase
        .from('medications')
        .delete()
        .eq('id', id);
  }
}