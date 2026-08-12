// lib/features/suppliers/domain/models/supplier_contact_model.dart

import 'package:equatable/equatable.dart';

/// Encapsulates the contact person and communication details for a supplier.
class SupplierContactModel extends Equatable {
  final String contactPerson;
  final String designation;
  final String email;
  final String primaryPhone;
  final String? secondaryPhone;
  final String? whatsapp;
  final String? website;

  const SupplierContactModel({
    required this.contactPerson,
    required this.designation,
    required this.email,
    required this.primaryPhone,
    this.secondaryPhone,
    this.whatsapp,
    this.website,
  });

  SupplierContactModel copyWith({
    String? contactPerson,
    String? designation,
    String? email,
    String? primaryPhone,
    String? secondaryPhone,
    String? whatsapp,
    String? website,
  }) {
    return SupplierContactModel(
      contactPerson: contactPerson ?? this.contactPerson,
      designation: designation ?? this.designation,
      email: email ?? this.email,
      primaryPhone: primaryPhone ?? this.primaryPhone,
      secondaryPhone: secondaryPhone ?? this.secondaryPhone,
      whatsapp: whatsapp ?? this.whatsapp,
      website: website ?? this.website,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'contactPerson': contactPerson,
      'designation': designation,
      'email': email,
      'primaryPhone': primaryPhone,
      'secondaryPhone': secondaryPhone,
      'whatsapp': whatsapp,
      'website': website,
    };
  }

  factory SupplierContactModel.fromJson(Map<String, dynamic> json) {
    return SupplierContactModel(
      contactPerson: json['contactPerson'] as String? ?? '',
      designation: json['designation'] as String? ?? '',
      email: json['email'] as String? ?? '',
      primaryPhone: json['primaryPhone'] as String? ?? '',
      secondaryPhone: json['secondaryPhone'] as String?,
      whatsapp: json['whatsapp'] as String?,
      website: json['website'] as String?,
    );
  }

  @override
  List<Object?> get props => [
    contactPerson,
    designation,
    email,
    primaryPhone,
    secondaryPhone,
    whatsapp,
    website,
  ];
}