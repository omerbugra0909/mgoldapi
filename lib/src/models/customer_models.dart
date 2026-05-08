class Customer {
  const Customer({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
  });

  final int id;
  final String name;
  final String phone;
  final String? email;

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['id'] as int? ?? json['Id'] as int? ?? 0,
      name: json['name'] as String? ?? json['Name'] as String? ?? '',
      phone: json['phone'] as String? ?? json['Phone'] as String? ?? '',
      email: json['email'] as String? ?? json['Email'] as String?,
    );
  }
}

class CustomerPayload {
  const CustomerPayload({required this.name, required this.phone, this.email});

  final String name;
  final String phone;
  final String? email;

  Map<String, dynamic> toJson() => {
    'name': name,
    'phone': phone,
    'email': email,
  };
}
