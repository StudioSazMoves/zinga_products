// lib/features/suppliers/domain/models/supplier_address_model.dart

import 'package:equatable/equatable.dart';

/// Encapsulates the geographical and physical address of a supplier.
class SupplierAddressModel extends Equatable {
  final String address;
  final String city;
  final String district;
  final String province;
  final String country;
  final String postalCode;

  const SupplierAddressModel({
    required this.address,
    required this.city,
    required this.district,
    required this.province,
    required this.country,
    required this.postalCode,
  });

  SupplierAddressModel copyWith({
    String? address,
    String? city,
    String? district,
    String? province,
    String? country,
    String? postalCode,
  }) {
    return SupplierAddressModel(
      address: address ?? this.address,
      city: city ?? this.city,
      district: district ?? this.district,
      province: province ?? this.province,
      country: country ?? this.country,
      postalCode: postalCode ?? this.postalCode,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'address': address,
      'city': city,
      'district': district,
      'province': province,
      'country': country,
      'postalCode': postalCode,
    };
  }

  factory SupplierAddressModel.fromJson(Map<String, dynamic> json) {
    return SupplierAddressModel(
      address: json['address'] as String? ?? '',
      city: json['city'] as String? ?? '',
      district: json['district'] as String? ?? '',
      province: json['province'] as String? ?? '',
      country: json['country'] as String? ?? '',
      postalCode: json['postalCode'] as String? ?? '',
    );
  }

  @override
  List<Object?> get props => [
    address,
    city,
    district,
    province,
    country,
    postalCode,
  ];
}