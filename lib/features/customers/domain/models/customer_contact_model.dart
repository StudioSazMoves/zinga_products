// lib/features/customers/domain/models/customer_contact_model.dart

import 'package:equatable/equatable.dart';

/// Encapsulates the contact details for a customer.
class CustomerContactModel extends Equatable {
  final String email;
  final String primaryPhone;
  final String? secondaryPhone;
  final String? whatsappNumber;

  const CustomerContactModel({
    required this.email,
    required this.primaryPhone,
    this.secondaryPhone,
    this.whatsappNumber,
  });

  CustomerContactModel copyWith({
    String? email,
    String? primaryPhone,
    String? secondaryPhone,
    String? whatsappNumber,
  }) {
    return CustomerContactModel(
      email: email ?? this.email,
      primaryPhone: primaryPhone ?? this.primaryPhone,
      secondaryPhone: secondaryPhone ?? this.secondaryPhone,
      whatsappNumber: whatsappNumber ?? this.whatsappNumber,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'primaryPhone': primaryPhone,
      'secondaryPhone': secondaryPhone,
      'whatsappNumber': whatsappNumber,
    };
  }

  factory CustomerContactModel.fromJson(Map<String, dynamic> json) {
    return CustomerContactModel(
      email: json['email'] as String? ?? '',
      primaryPhone: json['primaryPhone'] as String? ?? '',
      secondaryPhone: json['secondaryPhone'] as String?,
      whatsappNumber: json['whatsappNumber'] as String?,
    );
  }

  @override
  List<Object?> get props => [email, primaryPhone, secondaryPhone, whatsappNumber];
}