import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  static const String supabaseUrl = 'https://wmlijrchrhkvwvhfvbwa.supabase.co';
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6IndtbGlqcmNocmhrdnd2aGZ2YndhIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjQwNzE0NDMsImV4cCI6MjA3OTY0NzQ0M30.MnGXWJj97h2hSqNB2WMTnP41BXarAKLJYLnjg5KGoLU';

  Future<void> initialize() async {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
    );
  }

  SupabaseClient get client => Supabase.instance.client;
}