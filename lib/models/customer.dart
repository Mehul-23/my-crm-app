class Customer {
  final String id;
  final String name;
  final String contactNumber;
  final String address;
  final String branch;
  final String email;
  final DateTime createdAt;

  Customer({
    required this.id,
    required this.name,
    required this.contactNumber,
    required this.address,
    required this.branch,
    required this.email,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'contact_number': contactNumber,
      'address': address,
      'branch': branch,
      'email': email,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['id'] as String,
      name: json['name'] as String,
      contactNumber: json['contact_number'] as String,
      address: json['address'] as String? ?? json['location'] as String? ?? '',
      branch: json['branch'] as String,
      email: json['email'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Customer copyWith({
    String? id,
    String? name,
    String? contactNumber,
    String? address,
    String? branch,
    String? email,
    DateTime? createdAt,
  }) {
    return Customer(
      id: id ?? this.id,
      name: name ?? this.name,
      contactNumber: contactNumber ?? this.contactNumber,
      address: address ?? this.address,
      branch: branch ?? this.branch,
      email: email ?? this.email,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
