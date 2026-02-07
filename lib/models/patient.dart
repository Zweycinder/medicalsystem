class Patient {
  final String id;
  final String nationalId;
  final String firstName;
  final String lastName;
  final DateTime dateOfBirth;
  final String gender;
  final String? phone;
  final String? email;
  final String? address;
  final bool isActive;
  final DateTime createdAt;

  Patient({
    required this.id,
    required this.nationalId,
    required this.firstName,
    required this.lastName,
    required this.dateOfBirth,
    required this.gender,
    this.phone,
    this.email,
    this.address,
    required this.isActive,
    required this.createdAt,
  });

  factory Patient.fromJson(Map<String, dynamic> json) {
    return Patient(
      id: json['id'],
      nationalId: json['national_id'] ?? '',
      firstName: json['first_name'],
      lastName: json['last_name'],
      dateOfBirth: DateTime.parse(json['date_of_birth']),
      gender: json['gender'],
      phone: json['phone'],
      email: json['email'],
      address: json['address'],
      isActive: json['is_active'] ?? true,
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'national_id': nationalId,
      'first_name': firstName,
      'last_name': lastName,
      'date_of_birth': dateOfBirth.toIso8601String(),
      'gender': gender,
      'phone': phone,
      'email': email,
      'address': address,
      'is_active': isActive,
    };
  }

  String get fullName => '$firstName $lastName';
  int get age => DateTime.now().difference(dateOfBirth).inDays ~/ 365;
}