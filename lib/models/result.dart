class Result {
  final String id;
  final String orderId;
  final String? resultValue;
  final String? resultUnit;
  final String? normalRange;
  final String? abnormalFlag;
  final String? notes;
  final String? performedBy;
  final DateTime performedAt;
  final String? verifiedBy;
  final DateTime? verifiedAt;

  Result({
    required this.id,
    required this.orderId,
    this.resultValue,
    this.resultUnit,
    this.normalRange,
    this.abnormalFlag,
    this.notes,
    this.performedBy,
    required this.performedAt,
    this.verifiedBy,
    this.verifiedAt,
  });

  factory Result.fromJson(Map<String, dynamic> json) {
    return Result(
      id: json['id'],
      orderId: json['order_id'],
      resultValue: json['result_value'],
      resultUnit: json['result_unit'],
      normalRange: json['normal_range'],
      abnormalFlag: json['abnormal_flag'],
      notes: json['notes'],
      performedBy: json['performed_by'],
      performedAt: DateTime.parse(json['performed_at']),
      verifiedBy: json['verified_by'],
      verifiedAt: json['verified_at'] != null ? DateTime.parse(json['verified_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'order_id': orderId,
      'result_value': resultValue,
      'result_unit': resultUnit,
      'normal_range': normalRange,
      'abnormal_flag': abnormalFlag,
      'notes': notes,
      'performed_by': performedBy,
    };
  }
}