class Order {
  final String id;
  final String patientId;
  final String? encounterId;
  final String orderType;
  final String testName;
  final String? description;
  final String status;
  final String orderedBy;
  final DateTime orderedAt;
  final DateTime? completedAt;
  final String priority;

  Order({
    required this.id,
    required this.patientId,
    this.encounterId,
    required this.orderType,
    required this.testName,
    this.description,
    required this.status,
    required this.orderedBy,
    required this.orderedAt,
    this.completedAt,
    required this.priority,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'],
      patientId: json['patient_id'],
      encounterId: json['encounter_id'],
      orderType: json['order_type'],
      testName: json['test_name'],
      description: json['description'],
      status: json['status'],
      orderedBy: json['ordered_by'],
      orderedAt: DateTime.parse(json['ordered_at']),
      completedAt: json['completed_at'] != null ? DateTime.parse(json['completed_at']) : null,
      priority: json['priority'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'patient_id': patientId,
      'encounter_id': encounterId,
      'order_type': orderType,
      'test_name': testName,
      'description': description,
      'status': status,
      'ordered_by': orderedBy,
      'priority': priority,
    };
  }
}