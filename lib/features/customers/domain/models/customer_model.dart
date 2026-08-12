// lib/features/customers/domain/models/customer_model.dart

import 'package:equatable/equatable.dart';
import 'customer_status.dart';
import 'customer_constants.dart';
import 'customer_contact_model.dart';
import 'customer_address_model.dart';

/// Master Enterprise Customer Model for ZINGA PRODUCTS.
class CustomerModel extends Equatable {
  // Identity
  final String customerId;
  final String customerCode; // e.g., CUST-1001
  final String customerType; // Retail, Wholesale, Export
  final String fullName;
  final String? businessName;

  // Legal & Tax Info
  final String? nicOrPassport;
  final String? businessRegistrationNumber;
  final String? vatNumber;

  // Contact & Demographics
  final CustomerContactModel contactInfo;
  final DateTime? dateOfBirth;
  final String gender;
  final List<CustomerAddressModel> addresses;

  // Business & Credit
  final String customerGroup;
  final double creditLimit;
  final int creditPeriodDays;
  final double loyaltyPoints;

  // Metadata
  final CustomerStatus status;
  final String createdBy;
  final String? updatedBy;
  final DateTime createdDate;
  final DateTime? updatedDate;

  const CustomerModel({
    required this.customerId,
    required this.customerCode,
    this.customerType = CustomerConstants.typeRetail,
    required this.fullName,
    this.businessName,
    this.nicOrPassport,
    this.businessRegistrationNumber,
    this.vatNumber,
    required this.contactInfo,
    this.dateOfBirth,
    this.gender = CustomerConstants.genderNotSpecified,
    this.addresses = const [],
    this.customerGroup = CustomerConstants.groupGeneral,
    this.creditLimit = 0.0,
    this.creditPeriodDays = 0,
    this.loyaltyPoints = 0.0,
    this.status = CustomerStatus.pending,
    required this.createdBy,
    this.updatedBy,
    required this.createdDate,
    this.updatedDate,
  });

  CustomerModel copyWith({
    String? customerId,
    String? customerCode,
    String? customerType,
    String? fullName,
    String? businessName,
    String? nicOrPassport,
    String? businessRegistrationNumber,
    String? vatNumber,
    CustomerContactModel? contactInfo,
    DateTime? dateOfBirth,
    String? gender,
    List<CustomerAddressModel>? addresses,
    String? customerGroup,
    double? creditLimit,
    int? creditPeriodDays,
    double? loyaltyPoints,
    CustomerStatus? status,
    String? createdBy,
    String? updatedBy,
    DateTime? createdDate,
    DateTime? updatedDate,
  }) {
    return CustomerModel(
      customerId: customerId ?? this.customerId,
      customerCode: customerCode ?? this.customerCode,
      customerType: customerType ?? this.customerType,
      fullName: fullName ?? this.fullName,
      businessName: businessName ?? this.businessName,
      nicOrPassport: nicOrPassport ?? this.nicOrPassport,
      businessRegistrationNumber: businessRegistrationNumber ?? this.businessRegistrationNumber,
      vatNumber: vatNumber ?? this.vatNumber,
      contactInfo: contactInfo ?? this.contactInfo,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      addresses: addresses ?? this.addresses,
      customerGroup: customerGroup ?? this.customerGroup,
      creditLimit: creditLimit ?? this.creditLimit,
      creditPeriodDays: creditPeriodDays ?? this.creditPeriodDays,
      loyaltyPoints: loyaltyPoints ?? this.loyaltyPoints,
      status: status ?? this.status,
      createdBy: createdBy ?? this.createdBy,
      updatedBy: updatedBy ?? this.updatedBy,
      createdDate: createdDate ?? this.createdDate,
      updatedDate: updatedDate ?? this.updatedDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'customerId': customerId,
      'customerCode': customerCode,
      'customerType': customerType,
      'fullName': fullName,
      'businessName': businessName,
      'nicOrPassport': nicOrPassport,
      'businessRegistrationNumber': businessRegistrationNumber,
      'vatNumber': vatNumber,
      'contactInfo': contactInfo.toJson(),
      'dateOfBirth': dateOfBirth?.toIso8601String(),
      'gender': gender,
      'addresses': addresses.map((e) => e.toJson()).toList(),
      'customerGroup': customerGroup,
      'creditLimit': creditLimit,
      'creditPeriodDays': creditPeriodDays,
      'loyaltyPoints': loyaltyPoints,
      'status': status.toJson(),
      'createdBy': createdBy,
      'updatedBy': updatedBy,
      'createdDate': createdDate.toIso8601String(),
      'updatedDate': updatedDate?.toIso8601String(),
    };
  }

  factory CustomerModel.fromJson(Map<String, dynamic> json) {
    return CustomerModel(
      customerId: json['customerId'] as String? ?? '',
      customerCode: json['customerCode'] as String? ?? '',
      customerType: json['customerType'] as String? ?? CustomerConstants.typeRetail,
      fullName: json['fullName'] as String? ?? '',
      businessName: json['businessName'] as String?,
      nicOrPassport: json['nicOrPassport'] as String?,
      businessRegistrationNumber: json['businessRegistrationNumber'] as String?,
      vatNumber: json['vatNumber'] as String?,
      contactInfo: json['contactInfo'] != null
          ? CustomerContactModel.fromJson(json['contactInfo'] as Map<String, dynamic>)
          : const CustomerContactModel(email: '', primaryPhone: ''),
      dateOfBirth: json['dateOfBirth'] != null ? DateTime.tryParse(json['dateOfBirth'] as String) : null,
      gender: json['gender'] as String? ?? CustomerConstants.genderNotSpecified,
      addresses: (json['addresses'] as List<dynamic>?)
          ?.map((e) => CustomerAddressModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
          [],
      customerGroup: json['customerGroup'] as String? ?? CustomerConstants.groupGeneral,
      creditLimit: (json['creditLimit'] as num?)?.toDouble() ?? 0.0,
      creditPeriodDays: json['creditPeriodDays'] as int? ?? 0,
      loyaltyPoints: (json['loyaltyPoints'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] != null ? CustomerStatus.fromJson(json['status'] as String) : CustomerStatus.pending,
      createdBy: json['createdBy'] as String? ?? '',
      updatedBy: json['updatedBy'] as String?,
      createdDate: json['createdDate'] != null ? DateTime.parse(json['createdDate'] as String) : DateTime.now(),
      updatedDate: json['updatedDate'] != null ? DateTime.parse(json['updatedDate'] as String) : null,
    );
  }

  @override
  List<Object?> get props => [
    customerId,
    customerCode,
    customerType,
    fullName,
    businessName,
    nicOrPassport,
    businessRegistrationNumber,
    vatNumber,
    contactInfo,
    dateOfBirth,
    gender,
    addresses,
    customerGroup,
    creditLimit,
    creditPeriodDays,
    loyaltyPoints,
    status,
    createdBy,
    updatedBy,
    createdDate,
    updatedDate,
  ];
}