// lib/features/suppliers/domain/models/supplier_model.dart

import 'package:equatable/equatable.dart';
import 'supplier_status.dart';
import 'supplier_constants.dart';
import 'supplier_contact_model.dart';
import 'supplier_address_model.dart';

/// Master Enterprise Supplier Model for ZINGA PRODUCTS.
class SupplierModel extends Equatable {
  // Identity
  final String supplierId;
  final String supplierCode;
  final String supplierType;
  final String companyName;
  final String supplierName;

  // Legal & Tax Info
  final String? businessRegistrationNumber;
  final String? vatNumber;
  final String? taxNumber;

  // Location & Contact
  final SupplierAddressModel addressInfo;
  final SupplierContactModel contactInfo;

  // Financial & Commercial
  final String paymentTerms;
  final double creditLimit;
  final String? bankDetails;
  final String currency;

  // Metadata & Status
  final SupplierStatus status;
  final double rating; // E.g., out of 5.0 for supplier performance
  final String createdBy;
  final String? updatedBy;
  final DateTime createdDate;
  final DateTime? updatedDate;

  const SupplierModel({
    required this.supplierId,
    required this.supplierCode,
    this.supplierType = SupplierConstants.typeLocal,
    required this.companyName,
    required this.supplierName,
    this.businessRegistrationNumber,
    this.vatNumber,
    this.taxNumber,
    required this.addressInfo,
    required this.contactInfo,
    this.paymentTerms = SupplierConstants.defaultPaymentTerms,
    this.creditLimit = 0.0,
    this.bankDetails,
    this.currency = SupplierConstants.defaultCurrency,
    this.status = SupplierStatus.active,
    this.rating = 0.0,
    required this.createdBy,
    this.updatedBy,
    required this.createdDate,
    this.updatedDate,
  });

  SupplierModel copyWith({
    String? supplierId,
    String? supplierCode,
    String? supplierType,
    String? companyName,
    String? supplierName,
    String? businessRegistrationNumber,
    String? vatNumber,
    String? taxNumber,
    SupplierAddressModel? addressInfo,
    SupplierContactModel? contactInfo,
    String? paymentTerms,
    double? creditLimit,
    String? bankDetails,
    String? currency,
    SupplierStatus? status,
    double? rating,
    String? createdBy,
    String? updatedBy,
    DateTime? createdDate,
    DateTime? updatedDate,
  }) {
    return SupplierModel(
      supplierId: supplierId ?? this.supplierId,
      supplierCode: supplierCode ?? this.supplierCode,
      supplierType: supplierType ?? this.supplierType,
      companyName: companyName ?? this.companyName,
      supplierName: supplierName ?? this.supplierName,
      businessRegistrationNumber: businessRegistrationNumber ?? this.businessRegistrationNumber,
      vatNumber: vatNumber ?? this.vatNumber,
      taxNumber: taxNumber ?? this.taxNumber,
      addressInfo: addressInfo ?? this.addressInfo,
      contactInfo: contactInfo ?? this.contactInfo,
      paymentTerms: paymentTerms ?? this.paymentTerms,
      creditLimit: creditLimit ?? this.creditLimit,
      bankDetails: bankDetails ?? this.bankDetails,
      currency: currency ?? this.currency,
      status: status ?? this.status,
      rating: rating ?? this.rating,
      createdBy: createdBy ?? this.createdBy,
      updatedBy: updatedBy ?? this.updatedBy,
      createdDate: createdDate ?? this.createdDate,
      updatedDate: updatedDate ?? this.updatedDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'supplierId': supplierId,
      'supplierCode': supplierCode,
      'supplierType': supplierType,
      'companyName': companyName,
      'supplierName': supplierName,
      'businessRegistrationNumber': businessRegistrationNumber,
      'vatNumber': vatNumber,
      'taxNumber': taxNumber,
      'addressInfo': addressInfo.toJson(),
      'contactInfo': contactInfo.toJson(),
      'paymentTerms': paymentTerms,
      'creditLimit': creditLimit,
      'bankDetails': bankDetails,
      'currency': currency,
      'status': status.toJson(),
      'rating': rating,
      'createdBy': createdBy,
      'updatedBy': updatedBy,
      'createdDate': createdDate.toIso8601String(),
      'updatedDate': updatedDate?.toIso8601String(),
    };
  }

  factory SupplierModel.fromJson(Map<String, dynamic> json) {
    return SupplierModel(
      supplierId: json['supplierId'] as String? ?? '',
      supplierCode: json['supplierCode'] as String? ?? '',
      supplierType: json['supplierType'] as String? ?? SupplierConstants.typeLocal,
      companyName: json['companyName'] as String? ?? '',
      supplierName: json['supplierName'] as String? ?? '',
      businessRegistrationNumber: json['businessRegistrationNumber'] as String?,
      vatNumber: json['vatNumber'] as String?,
      taxNumber: json['taxNumber'] as String?,
      addressInfo: json['addressInfo'] != null
          ? SupplierAddressModel.fromJson(json['addressInfo'] as Map<String, dynamic>)
          : const SupplierAddressModel(
          address: '', city: '', district: '', province: '', country: '', postalCode: ''),
      contactInfo: json['contactInfo'] != null
          ? SupplierContactModel.fromJson(json['contactInfo'] as Map<String, dynamic>)
          : const SupplierContactModel(
          contactPerson: '', designation: '', email: '', primaryPhone: ''),
      paymentTerms: json['paymentTerms'] as String? ?? SupplierConstants.defaultPaymentTerms,
      creditLimit: (json['creditLimit'] as num?)?.toDouble() ?? 0.0,
      bankDetails: json['bankDetails'] as String?,
      currency: json['currency'] as String? ?? SupplierConstants.defaultCurrency,
      status: json['status'] != null ? SupplierStatus.fromJson(json['status'] as String) : SupplierStatus.active,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      createdBy: json['createdBy'] as String? ?? '',
      updatedBy: json['updatedBy'] as String?,
      createdDate: json['createdDate'] != null ? DateTime.parse(json['createdDate'] as String) : DateTime.now(),
      updatedDate: json['updatedDate'] != null ? DateTime.parse(json['updatedDate'] as String) : null,
    );
  }

  @override
  List<Object?> get props => [
    supplierId,
    supplierCode,
    supplierType,
    companyName,
    supplierName,
    businessRegistrationNumber,
    vatNumber,
    taxNumber,
    addressInfo,
    contactInfo,
    paymentTerms,
    creditLimit,
    bankDetails,
    currency,
    status,
    rating,
    createdBy,
    updatedBy,
    createdDate,
    updatedDate,
  ];
}