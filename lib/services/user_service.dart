import 'package:medicalfinalproject/services/supabase_service.dart';

import '../models/user.dart';

class UserService {
  final _supabase = SupabaseService().client;

  Future<AppUser?> getCurrentUser() async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return null;

    final response = await _supabase
        .from('users')
        .select()
        .eq('id', userId)
        .single();

    return AppUser.fromJson(response);
  }

  Future<List<AppUser>> getUsersByRole(String role) async {
    final response = await _supabase
        .from('users')
        .select()
        .eq('role', role)
        .eq('is_active', true);

    return (response as List).map((json) => AppUser.fromJson(json)).toList();
  }

  Future<void> updateUserProfile(String userId, Map<String, dynamic> updates) async {
    await _supabase
        .from('users')
        .update(updates)
        .eq('id', userId);
  }

  Future<void> deleteUser(String id) async {
    try {
      await _supabase
          .from('users')
          .delete()
          .eq('id', id);

      await _supabase.auth.admin.deleteUser(id);

    } catch (e) {
      print('Error deleting user: $e');
      rethrow;
    }
  }
}