import 'package:medicalfinalproject/services/supabase_service.dart';

import '../models/patient.dart';

class PatientService {
  final _supabase = SupabaseService().client;

  Future<List<Patient>> getPatients() async {
    final response = await _supabase
        .from('patients')
        .select()
        .eq('is_active', true)
        .order('created_at', ascending: false);

    return (response as List).map((json) => Patient.fromJson(json)).toList();
  }

  Future<Patient?> getPatient(String id) async {
    final response = await _supabase
        .from('patients')
        .select()
        .eq('id', id)
        .single();

    return Patient.fromJson(response);
  }

  Future<List<Patient>> searchPatients(String query) async {
    final response = await _supabase
        .from('patients')
        .select()
        .or('first_name.ilike.%$query%,last_name.ilike.%$query%,national_id.ilike.%$query%,phone.ilike.%$query%,email.ilike.%$query%')
        .eq('is_active', true);

    return (response as List).map((json) => Patient.fromJson(json)).toList();
  }

  Future<void> addPatient(Patient patient) async {
    await _supabase
        .from('patients')
        .insert(patient.toJson());
  }

  Future<void> updatePatient(String id, Map<String, dynamic> updates) async {
    await _supabase
        .from('patients')
        .update(updates)
        .eq('id', id);
  }

  Future<void> deletePatient(String id) async {
    await _supabase
        .from('patients')
        .update({'is_active': false})
        .eq('id', id);
  }
}