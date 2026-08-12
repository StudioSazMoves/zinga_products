// lib/features/settings/domain/models/company_profile_model.dart

import 'package:equatable/equatable.dart';
import 'currency_model.dart';
import 'language_model.dart';

/// Master Enterprise Company Profile & Settings Model for ZINGA PRODUCTS.
class CompanyProfileModel extends Equatable {
  final String companyId;
  final String companyName;
  final String brandName;
  final String registrationNumber;
  final String taxIdentificationNumber;
  final String email;
  final String phone;
  final String address;
  final String logoUrl;
  final String timeZone;
  final CurrencyModel defaultCurrency;
  final LanguageModel defaultLanguage;
  final String businessHours;
  final double defaultTaxRate;
  final String invoicePrefix;
  final String receiptFooterNote;
  final DateTime updatedDate;

  const CompanyProfileModel({
    required this.companyId,
    required this.companyName,
    required this.brandName,
    required this.registrationNumber,
    required this.taxIdentificationNumber,
    required this.email,
    required this.phone,
    required this.address,
    this.logoUrl = '',
    this.timeZone = 'Asia/Colombo',
    required this.defaultCurrency,
    required this.defaultLanguage,
    this.businessHours = '08:00 AM - 06:00 PM',
    this.defaultTaxRate = 0.0,
    this.invoicePrefix = 'INV-',
    this.receiptFooterNote = 'Thank you for shopping with ZINGA PRODUCTS!',
    required this.updatedDate,
  });

  CompanyProfileModel copyWith({
    String? companyId,
    String? companyName,
    String? brandName,
    String? registrationNumber,
    String? taxIdentificationNumber,
    String? email,
    String? phone,
    String? address,
    String? logoUrl,
    String? timeZone,
    CurrencyModel? defaultCurrency,
    LanguageModel? defaultLanguage,
    String? businessHours,
    double? defaultTaxRate,
    String? invoicePrefix,
    String? receiptFooterNote,
    DateTime? updatedDate,
  }) {
    return CompanyProfileModel(
      companyId: companyId ?? this.companyId,
      companyName: companyName ?? this.companyName,
      brandName: brandName ?? this.brandName,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      taxIdentificationNumber: taxIdentificationNumber ?? this.taxIdentificationNumber,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      logoUrl: logoUrl ?? this.logoUrl,
      timeZone: timeZone ?? this.timeZone,
      defaultCurrency: defaultCurrency ?? this.defaultCurrency,
      defaultLanguage: defaultLanguage ?? this.defaultLanguage,
      businessHours: businessHours ?? this.businessHours,
      defaultTaxRate: defaultTaxRate ?? this.defaultTaxRate,
      invoicePrefix: invoicePrefix ?? this.invoicePrefix,
      receiptFooterNote: receiptFooterNote ?? this.receiptFooterNote,
      updatedDate: updatedDate ?? this.updatedDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'companyId': companyId,
      'companyName': companyName,
      'brandName': brandName,
      'registrationNumber': registrationNumber,
      'taxIdentificationNumber': taxIdentificationNumber,
      'email': email,
      'phone': phone,
      'address': address,
      'logoUrl': logoUrl,
      'timeZone': timeZone,
      'defaultCurrency': defaultCurrency.toJson(),
      'defaultLanguage': defaultLanguage.toJson(),
      'businessHours': businessHours,
      'defaultTaxRate': defaultTaxRate,
      'invoicePrefix': invoicePrefix,
      'receiptFooterNote': receiptFooterNote,
      'updatedDate': updatedDate.toIso8601String(),
    };
  }

  factory CompanyProfileModel.fromJson(Map<String, dynamic> json) {
    return CompanyProfileModel(
      companyId: json['companyId'] as String? ?? 'COMP_001',
      companyName: json['companyName'] as String? ?? 'CNS Healthy Expert (Pvt) Ltd',
      brandName: json['brandName'] as String? ?? 'ZINGA PRODUCTS',
      registrationNumber: json['registrationNumber'] as String? ?? '',
      taxIdentificationNumber: json['taxIdentificationNumber'] as String? ?? '',
      email: json['email'] as String? ?? 'info@zingaproducts.com',
      phone: json['phone'] as String? ?? '',
      address: json['address'] as String? ?? '',
      logoUrl: json['logoUrl'] as String? ?? '',
      timeZone: json['timeZone'] as String? ?? 'Asia/Colombo',
      defaultCurrency: json['defaultCurrency'] != null
          ? CurrencyModel.fromJson(json['defaultCurrency'] as Map<String, dynamic>)
          : const CurrencyModel(currencyCode: 'LKR', currencySymbol: 'Rs', currencyName: 'Sri Lankan Rupee', exchangeRateToBase: 1.0),
      defaultLanguage: json['defaultLanguage'] != null
          ? LanguageModel.fromJson(json['defaultLanguage'] as Map<String, dynamic>)
          : const LanguageModel(languageCode: 'en', languageName: 'English', countryCode: 'US'),
      businessHours: json['businessHours'] as String? ?? '08:00 AM - 06:00 PM',
      defaultTaxRate: (json['defaultTaxRate'] as num?)?.toDouble() ?? 0.0,
      invoicePrefix: json['invoicePrefix'] as String? ?? 'INV-',
      receiptFooterNote: json['receiptFooterNote'] as String? ?? 'Thank you for shopping with ZINGA PRODUCTS!',
      updatedDate: json['updatedDate'] != null ? DateTime.parse(json['updatedDate'] as String) : DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [
    companyId,
    companyName,
    brandName,
    registrationNumber,
    taxIdentificationNumber,
    email,
    phone,
    address,
    logoUrl,
    timeZone,
    defaultCurrency,
    defaultLanguage,
    businessHours,
    defaultTaxRate,
    invoicePrefix,
    receiptFooterNote,
    updatedDate,
  ];
}