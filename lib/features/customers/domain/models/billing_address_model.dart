// lib/features/customers/domain/models/billing_address_model.dart

import 'package:equatable/equatable.dart';

/// Enterprise model for managing customer billing addresses.
/// Includes fields for B2B invoicing and tax compliance.
class BillingAddressModel extends Equatable {
  final String id;
  final String customerId;
  final String? companyName;
  final String? taxNumber; // VAT / TIN Number
  final String addressLine1;
  final String? addressLine2;
  final String city;
  final String state;
  final String postalCode;
  final String country;
  final bool isDefault;

  const BillingAddressModel({
    required this.id,
    required this.customerId,
    this.companyName,
    this.taxNumber,
    required this.addressLine1,
    this.addressLine2,
    required this.city,
    required this.state,
    required this.postalCode,
    required this.country,
    this.isDefault = false,
  });

  BillingAddressModel copyWith({
    String? id,
    String? customerId,
    String? companyName,
    String? taxNumber,
    String? addressLine1,
    String? addressLine2,
    String? city,
    String? state,
    String? postalCode,
    String? country,
    bool? isDefault,
  }) {
    return BillingAddressModel(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      companyName: companyName ?? this.companyName,
      taxNumber: taxNumber ?? this.taxNumber,
      addressLine1: addressLine1 ?? this.addressLine1,
      addressLine2: addressLine2 ?? this.addressLine2,
      city: city ?? this.city,
      state: state ?? this.state,
      postalCode: postalCode ?? this.postalCode,
      country: country ?? this.country,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customerId': customerId,
      'companyName': companyName,
      'taxNumber': taxNumber,
      'addressLine1': addressLine1,
      'addressLine2': addressLine2,
      'city': city,
      'state': state,
      'postalCode': postalCode,
      'country': country,
      'isDefault': isDefault,
    };
  }

  factory BillingAddressModel.fromJson(Map<String, dynamic> json) {
    return BillingAddressModel(
      id: json['id'] as String? ?? '',
      customerId: json['customerId'] as String? ?? '',
      companyName: json['companyName'] as String?,
      taxNumber: json['taxNumber'] as String?,
      addressLine1: json['addressLine1'] as String? ?? '',
      addressLine2: json['addressLine2'] as String?,
      city: json['city'] as String? ?? '',
      state: json['state'] as String? ?? '',
      postalCode: json['postalCode'] as String? ?? '',
      country: json['country'] as String? ?? '',
      isDefault: json['isDefault'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [
    id,
    customerId,
    companyName,
    taxNumber,
    addressLine1,
    addressLine2,
    city,
    state,
    postalCode,
    country,
    isDefault,
  ];
}