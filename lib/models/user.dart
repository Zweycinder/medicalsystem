class AppUser {
  final String id;
  final String email;
  final String role;
  final String firstName;
  final String lastName;
  final String? phone;
  final String? specialization;
  final String? licenseNumber;
  final bool isActive;
  final DateTime createdAt;

  AppUser({
    required this.id,
    required this.email,
    required this.role,
    required this.firstName,
    required this.lastName,
    this.phone,
    this.specialization,
    this.licenseNumber,
    required this.isActive,
    required this.createdAt,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'],
      email: json['email'],
      role: json['role'],
      firstName: json['first_name'],
      lastName: json['last_name'],
      phone: json['phone'],
      specialization: json['specialization'],
      licenseNumber: json['license_number'],
      isActive: json['is_active'] ?? true,
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  String get fullName => '$firstName $lastName';
  bool get isDoctor => role == 'doctor';
  bool get isNurse => role == 'nurse';
  bool get isAdmin => role == 'admin';
}