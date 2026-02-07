class AuditLog {
  final String id;
  final String? userId;
  final String action;
  final String tableName;
  final String recordId;
  final Map<String, dynamic>? oldValues;
  final Map<String, dynamic>? newValues;
  final String? description;
  final DateTime createdAt;

  // User info (from join)
  final String? userEmail;
  final String? userFirstName;
  final String? userLastName;
  final String? userRole;

  AuditLog({
    required this.id,
    this.userId,
    required this.action,
    required this.tableName,
    required this.recordId,
    this.oldValues,
    this.newValues,
    this.description,
    required this.createdAt,
    this.userEmail,
    this.userFirstName,
    this.userLastName,
    this.userRole,
  });

  factory AuditLog.fromJson(Map<String, dynamic> json) {
    // Handle joined user data
    final userData = json['users'];
    final userEmail = userData != null ? userData['email'] : null;
    final userFirstName = userData != null ? userData['first_name'] : null;
    final userLastName = userData != null ? userData['last_name'] : null;
    final userRole = userData != null ? userData['role'] : null;

    return AuditLog(
      id: json['id'],
      userId: json['user_id'],
      action: json['action'],
      tableName: json['table_name'],
      recordId: json['record_id'],
      oldValues: json['old_values'],
      newValues: json['new_values'],
      description: json['description'],
      createdAt: DateTime.parse(json['created_at']),
      userEmail: userEmail,
      userFirstName: userFirstName,
      userLastName: userLastName,
      userRole: userRole,
    );
  }

  String get userDisplayName {
    if (userFirstName != null && userLastName != null) {
      return '$userFirstName $userLastName';
    }
    return userEmail ?? 'System';
  }

  String get userDisplayRole {
    return userRole ?? 'Unknown';
  }
}