import 'package:medicalfinalproject/services/supabase_service.dart';

import '../models/audit_log.dart';

class AuditService {
  final _supabase = SupabaseService().client;

  // Get all audit logs with pagination
  Future<List<AuditLog>> getAuditLogs({int page = 1, int pageSize = 50}) async {
    final start = (page - 1) * pageSize;

    final response = await _supabase
        .from('audit_logs')
        .select('''
          *,
          users:user_id (
            id, email, first_name, last_name, role
          )
        ''')
        .order('created_at', ascending: false)
        .range(start, start + pageSize - 1);

    return (response as List).map((json) => AuditLog.fromJson(json)).toList();
  }

  // Search audit logs
  Future<List<AuditLog>> searchAuditLogs(String query) async {
    final response = await _supabase
        .from('audit_logs')
        .select('''
          *,
          users:user_id (
            id, email, first_name, last_name, role
          )
        ''')
        .or('action.ilike.%$query%,table_name.ilike.%$query%')
        .order('created_at', ascending: false)
        .limit(100);

    return (response as List).map((json) => AuditLog.fromJson(json)).toList();
  }

  // Get logs by user
  Future<List<AuditLog>> getAuditLogsByUser(String userId) async {
    final response = await _supabase
        .from('audit_logs')
        .select('''
          *,
          users:user_id (
            id, email, first_name, last_name, role
          )
        ''')
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return (response as List).map((json) => AuditLog.fromJson(json)).toList();
  }

  // Get logs by table
  Future<List<AuditLog>> getAuditLogsByTable(String tableName) async {
    final response = await _supabase
        .from('audit_logs')
        .select('''
          *,
          users:user_id (
            id, email, first_name, last_name, role
          )
        ''')
        .eq('table_name', tableName)
        .order('created_at', ascending: false);

    return (response as List).map((json) => AuditLog.fromJson(json)).toList();
  }

  // Get logs by date range
  Future<List<AuditLog>> getAuditLogsByDateRange(DateTime startDate, DateTime endDate) async {
    final response = await _supabase
        .from('audit_logs')
        .select('''
          *,
          users:user_id (
            id, email, first_name, last_name, role
          )
        ''')
        .gte('created_at', startDate.toIso8601String())
        .lte('created_at', endDate.toIso8601String())
        .order('created_at', ascending: false);

    return (response as List).map((json) => AuditLog.fromJson(json)).toList();
  }

  // Manual audit log entry (for actions not captured by triggers)
  Future<void> logManualEvent({
    required String action,
    required String tableName,
    required String recordId,
    Map<String, dynamic>? oldValues,
    Map<String, dynamic>? newValues,
    String? description,
  }) async {
    try {
      await _supabase.from('audit_logs').insert({
        'user_id': _supabase.auth.currentUser?.id,
        'action': action,
        'table_name': tableName,
        'record_id': recordId,
        'old_values': oldValues,
        'new_values': newValues,
        'description': description,
      });
    } catch (e) {
      print('Error logging manual event: $e');
    }
  }

  // Get statistics
  Future<Map<String, dynamic>> getAuditStatistics() async {
    final response = await _supabase
        .from('audit_logs')
        .select('action, table_name, created_at');

    final logs = (response as List).cast<Map<String, dynamic>>();

    final today = DateTime.now();
    final yesterday = today.subtract(const Duration(days: 1));
    final lastWeek = today.subtract(const Duration(days: 7));

    final todayLogs = logs.where((log) {
      final createdAt = DateTime.parse(log['created_at']);
      return createdAt.isAfter(DateTime(today.year, today.month, today.day));
    }).toList();

    final yesterdayLogs = logs.where((log) {
      final createdAt = DateTime.parse(log['created_at']);
      return createdAt.isAfter(DateTime(yesterday.year, yesterday.month, yesterday.day)) &&
          createdAt.isBefore(DateTime(today.year, today.month, today.day));
    }).toList();

    final lastWeekLogs = logs.where((log) {
      final createdAt = DateTime.parse(log['created_at']);
      return createdAt.isAfter(lastWeek);
    }).toList();

    // Count by action type
    final actionCounts = <String, int>{};
    for (final log in logs) {
      final action = log['action'] as String;
      actionCounts[action] = (actionCounts[action] ?? 0) + 1;
    }

    // Count by table
    final tableCounts = <String, int>{};
    for (final log in logs) {
      final table = log['table_name'] as String;
      tableCounts[table] = (tableCounts[table] ?? 0) + 1;
    }

    return {
      'totalLogs': logs.length,
      'todayLogs': todayLogs.length,
      'yesterdayLogs': yesterdayLogs.length,
      'lastWeekLogs': lastWeekLogs.length,
      'actionCounts': actionCounts,
      'tableCounts': tableCounts,
    };
  }
}