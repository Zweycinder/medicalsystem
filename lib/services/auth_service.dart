import 'package:medicalfinalproject/services/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/user.dart';

class AuthService {
  final SupabaseClient _supabase = SupabaseService().client;

  User? get currentUser => _supabase.auth.currentUser;

  Stream<AuthState> get authStateChanges => _supabase.auth.onAuthStateChange;

  Future<String?> signUp(String email, String password, Map<String, dynamic> userData) async {
    try {
      final AuthResponse response = await _supabase.auth.signUp(
        email: email,
        password: password,
      );

      if (response.user != null) {
        // Create user profile in users table with admin privileges
        final userInsertResult = await _supabase.from('users').insert({
          'id': response.user!.id,
          'email': email,
          'role': userData['role'] ?? 'receptionist',
          'first_name': userData['firstName'],
          'last_name': userData['lastName'],
          'phone': userData['phone'],
          'specialization': userData['specialization'],
          'license_number': userData['licenseNumber'],
          'is_active': true,
        }).select();

        print('User profile created: $userInsertResult');
      }

      return response.user?.id;
    } catch (e) {
      print('Sign up error: $e');
      throw Exception('Sign up failed: $e');
    }
  }

  // Add a method specifically for admin creating users
  Future<String?> createUserAsAdmin(String email, String password, Map<String, dynamic> userData) async {
    try {
      // First create the auth user
      final UserResponse authResponse = await _supabase.auth.admin.createUser(
        AdminUserAttributes(
          email: email,
          password: password,
          emailConfirm: true, // Auto-confirm email
          userMetadata: {
            'firstName': userData['firstName'],
            'lastName': userData['lastName'],
          },
        ),
      );

      if (authResponse.user != null) {
        // Then create the user profile in public.users
        await _supabase.from('users').insert({
          'id': authResponse.user!.id,
          'email': email,
          'role': userData['role'] ?? 'receptionist',
          'first_name': userData['firstName'],
          'last_name': userData['lastName'],
          'phone': userData['phone'],
          'specialization': userData['specialization'],
          'license_number': userData['licenseNumber'],
          'is_active': true,
        });

        return authResponse.user!.id;
      }

      return null;
    } catch (e) {
      print('Admin create user error: $e');

      // Fallback to regular signup if admin API fails
      return await signUp(email, password, userData);
    }
  }


  Future<AuthResponse> signIn(String email, String password) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user != null) {
        print('✅ User signed in: ${response.user!.email}');

        // Verify user exists in public.users table
        try {
          final userProfile = await _supabase
              .from('users')
              .select()
              .eq('id', response.user!.id)
              .single();

          print('✅ User profile found: ${userProfile['first_name']} ${userProfile['last_name']}');
        } catch (e) {
          print('⚠️ User auth successful but profile missing in public.users: $e');
          // You might want to handle this case - create profile or sign out
        }
      }

      return response;
    } catch (e) {
      print('❌ Sign in failed: $e');
      rethrow;
    }
  }

  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  Future<void> resetPassword(String email) async {
    await _supabase.auth.resetPasswordForEmail(email);
  }

  Future<AppUser?> getCurrentUserProfile() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return null;

    try {
      final response = await _supabase
          .from('users')
          .select()
          .eq('id', user.id)
          .single();

      return AppUser.fromJson(response);
    } catch (e) {
      print('❌ Error getting user profile: $e');
      return null;
    }
  }

  // Add method to check if user has profile
  Future<bool> hasUserProfile(String userId) async {
    try {
      final response = await _supabase
          .from('users')
          .select('id')
          .eq('id', userId)
          .single();

      return response != null;
    } catch (e) {
      return false;
    }
  }
}