// lib/features/procurement/domain/models/supplier_model.dart

import 'package:equatable/equatable.dart';

/// Represents enterprise suppliers and vendors for raw materials and packaging.
class SupplierModel extends Equatable {
  final String supplierId;
  final String supplierName;
  final String contactPerson;
  final String email;
  final String phone;
  final String address;
  final String taxNumber;
  final String paymentTerms; // e.g., Net 30, Cash on Delivery
  final double rating;
  final bool isActive;
  final DateTime createdAt;

  const SupplierModel({
    required this.supplierId,
    required this.supplierName,
    required this.contactPerson,
    required this.email,
    required this.phone,
    required this.address,
    required this.taxNumber,
    required this.paymentTerms,
    this.rating = 5.0,
    this.isActive = true,
    required this.createdAt,
  });

  SupplierModel copyWith({
    String? supplierId,
    String? supplierName,
    String? contactPerson,
    String? email,
    String? phone,
    String? address,
    String? taxNumber,
    String? paymentTerms,
    double? rating,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return SupplierModel(
      supplierId: supplierId ?? this.supplierId,
      supplierName: supplierName ?? this.supplierName,
      contactPerson: contactPerson ?? this.contactPerson,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      taxNumber: taxNumber ?? this.taxNumber,
      paymentTerms: paymentTerms ?? this.paymentTerms,
      rating: rating ?? this.rating,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'supplierId': supplierId,
      'supplierName': supplierName,
      'contactPerson': contactPerson,
      'email': email,
      'phone': phone,
      'address': address,
      'taxNumber': taxNumber,
      'paymentTerms': paymentTerms,
      'rating': rating,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory SupplierModel.fromJson(Map<String, dynamic> json) {
    return SupplierModel(
      supplierId: json['supplierId'] as String? ?? '',
      supplierName: json['supplierName'] as String? ?? '',
      contactPerson: json['contactPerson'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      address: json['address'] as String? ?? '',
      taxNumber: json['taxNumber'] as String? ?? '',
      paymentTerms: json['paymentTerms'] as String? ?? 'Net 30',
      rating: (json['rating'] as num?)?.toDouble() ?? 5.0,
      isActive: json['isActive'] as bool? ?? true,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [
    supplierId,
    supplierName,
    contactPerson,
    email,
    phone,
    address,
    taxNumber,
    paymentTerms,
    rating,
    isActive,
    createdAt,
  ];
}