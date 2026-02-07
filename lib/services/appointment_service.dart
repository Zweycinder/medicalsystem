import 'package:medicalfinalproject/services/supabase_service.dart';

import '../models/appointment.dart';

class AppointmentService {
  final _supabase = SupabaseService().client;

  Future<List<Appointment>> getAppointments() async {
    try {
      final response = await _supabase
          .from('appointments')
          .select()
          .order('scheduled_date', ascending: true);

      return (response as List).map((json) => Appointment.fromJson(json)).toList();
    } catch (e) {
      print('Error fetching appointments: $e');
      rethrow;
    }
  }

  Future<List<Appointment>> getAppointmentsByPatient(String patientId) async {
    try {
      final response = await _supabase
          .from('appointments')
          .select()
          .eq('patient_id', patientId)
          .order('scheduled_date', ascending: false);

      return (response as List).map((json) => Appointment.fromJson(json)).toList();
    } catch (e) {
      print('Error fetching patient appointments: $e');
      rethrow;
    }
  }

  Future<List<Appointment>> getAppointmentsByDoctor(String doctorId) async {
    try {
      final response = await _supabase
          .from('appointments')
          .select()
          .eq('doctor_id', doctorId)
          .order('scheduled_date', ascending: true);

      return (response as List).map((json) => Appointment.fromJson(json)).toList();
    } catch (e) {
      print('Error fetching doctor appointments: $e');
      rethrow;
    }
  }

  Future<void> addAppointment(Appointment appointment) async {
    try {
      await _supabase
          .from('appointments')
          .insert(appointment.toJson());
    } catch (e) {
      print('Error adding appointment: $e');
      rethrow;
    }
  }

  Future<void> updateAppointment(String id, Map<String, dynamic> updates) async {
    try {
      await _supabase
          .from('appointments')
          .update(updates)
          .eq('id', id);
    } catch (e) {
      print('Error updating appointment: $e');
      rethrow;
    }
  }

  Future<void> updateAppointmentStatus(String id, String status) async {
    final updates = {'status': status};
    if (status == 'completed') {
      updates['completed_at'] = DateTime.now().toIso8601String();
    }

    try {
      await _supabase
          .from('appointments')
          .update(updates)
          .eq('id', id);
    } catch (e) {
      print('Error updating appointment status: $e');
      rethrow;
    }
  }

  Future<void> deleteAppointment(String id) async {
    try {
      await _supabase
          .from('appointments')
          .delete()
          .eq('id', id);
    } catch (e) {
      print('Error deleting appointment: $e');
      rethrow;
    }
  }
}