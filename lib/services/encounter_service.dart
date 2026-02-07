import 'package:medicalfinalproject/services/supabase_service.dart';

import '../models/encounter.dart';
import '../models/vital.dart';

class EncounterService {
  final _supabase = SupabaseService().client;

  Future<List<Encounter>> getEncountersByPatient(String patientId) async {
    final response = await _supabase
        .from('encounters')
        .select()
        .eq('patient_id', patientId)
        .order('encounter_date', ascending: false);

    return (response as List).map((json) => Encounter.fromJson(json)).toList();
  }

  Future<Encounter?> getEncounter(String id) async {
    final response = await _supabase
        .from('encounters')
        .select()
        .eq('id', id)
        .single();

    return response != null ? Encounter.fromJson(response) : null;
  }

  Future<void> deleteEncounter(String id) async {
    await _supabase
        .from('encounters')
        .delete()
        .eq('id', id);
  }

  Future<void> addEncounter(Encounter encounter) async {
    await _supabase
        .from('encounters')
        .insert(encounter.toJson());
  }

  Future<void> updateEncounter(String id, Map<String, dynamic> updates) async {
    await _supabase
        .from('encounters')
        .update(updates)
        .eq('id', id);
  }

  // Vitals
  Future<List<Vital>> getVitalsByEncounter(String encounterId) async {
    final response = await _supabase
        .from('vitals')
        .select()
        .eq('encounter_id', encounterId)
        .order('taken_at', ascending: false);

    return (response as List).map((json) => Vital.fromJson(json)).toList();
  }

  Future<void> addVital(Vital vital) async {
    await _supabase
        .from('vitals')
        .insert(vital.toJson());
  }
}