import 'package:medicalfinalproject/services/supabase_service.dart';

import '../models/problem.dart';

class ProblemService {
  final _supabase = SupabaseService().client;

  Future<List<Problem>> getProblemsByPatient(String patientId) async {
    final response = await _supabase
        .from('problems')
        .select()
        .eq('patient_id', patientId)
        .order('onset_date', ascending: false);

    return (response as List).map((json) => Problem.fromJson(json)).toList();
  }

  Future<void> addProblem(Problem problem) async {
    await _supabase
        .from('problems')
        .insert(problem.toJson());
  }

  Future<void> updateProblem(String id, Map<String, dynamic> updates) async {
    await _supabase
        .from('problems')
        .update(updates)
        .eq('id', id);
  }

  Future<void> deleteProblem(String id) async {
    await _supabase
        .from('problems')
        .delete()
        .eq('id', id);
  }
}