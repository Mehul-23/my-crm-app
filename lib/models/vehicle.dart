class Vehicle {
  final String id;
  final String customerId;
  final String carModel;
  final String registerNumber;
  final String serviceSelected;
  final String warranty;
  final double payment;
  final String gstNumber;
  final String? billPath;
  final DateTime? serviceDate;
  final int serviceStatus;
  final DateTime createdAt;

  Vehicle({
    required this.id,
    required this.customerId,
    required this.carModel,
    required this.registerNumber,
    required this.serviceSelected,
    required this.warranty,
    required this.payment,
    required this.gstNumber,
    this.billPath,
    this.serviceDate,
    this.serviceStatus = 1,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customer_id': customerId,
      'car_model': carModel,
      'register_number': registerNumber,
      'service_selected': serviceSelected,
      'warranty': warranty,
      'payment': payment,
      'gst_number': gstNumber,
      'bill_path': billPath,
      'service_date': serviceDate?.toIso8601String(),
      'service_status': serviceStatus,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    return Vehicle(
      id: json['id'] as String,
      customerId: json['customer_id'] as String,
      carModel: json['car_model'] as String,
      registerNumber: json['register_number'] as String,
      serviceSelected: json['service_selected'] as String,
      warranty: json['warranty'] as String,
      payment: (json['payment'] as num).toDouble(),
      gstNumber: json['gst_number'] as String,
      billPath: json['bill_path'] as String?,
      serviceDate: json['service_date'] != null
          ? DateTime.parse(json['service_date'] as String)
          : null,
      serviceStatus: json['service_status'] as int? ?? 1,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Vehicle copyWith({
    String? id,
    String? customerId,
    String? carModel,
    String? registerNumber,
    String? serviceSelected,
    String? warranty,
    double? payment,
    String? gstNumber,
    String? billPath,
    DateTime? serviceDate,
    int? serviceStatus,
    DateTime? createdAt,
  }) {
    return Vehicle(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      carModel: carModel ?? this.carModel,
      registerNumber: registerNumber ?? this.registerNumber,
      serviceSelected: serviceSelected ?? this.serviceSelected,
      warranty: warranty ?? this.warranty,
      payment: payment ?? this.payment,
      gstNumber: gstNumber ?? this.gstNumber,
      billPath: billPath ?? this.billPath,
      serviceDate: serviceDate ?? this.serviceDate,
      serviceStatus: serviceStatus ?? this.serviceStatus,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
