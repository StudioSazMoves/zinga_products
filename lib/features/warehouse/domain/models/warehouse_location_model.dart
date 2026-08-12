import 'package:equatable/equatable.dart';
import 'warehouse_constants.dart';

/// Immutable model representing the geographical and physical location
/// of a ZINGA PRODUCTS Enterprise Warehouse.
class WarehouseLocationModel extends Equatable {
  final String country;
  final String province;
  final String district;
  final String city;
  final String address;
  final String postalCode;
  final double? gpsLatitude;
  final double? gpsLongitude;

  const WarehouseLocationModel({
    this.country = WarehouseConstants.defaultCountry,
    required this.province,
    required this.district,
    required this.city,
    required this.address,
    required this.postalCode,
    this.gpsLatitude,
    this.gpsLongitude,
  });

  WarehouseLocationModel copyWith({
    String? country,
    String? province,
    String? district,
    String? city,
    String? address,
    String? postalCode,
    double? gpsLatitude,
    double? gpsLongitude,
  }) {
    // මෙතන return එක අනිවාර්යයි!
    return WarehouseLocationModel(
      country: country ?? this.country,
      province: province ?? this.province,
      district: district ?? this.district,
      city: city ?? this.city,
      address: address ?? this.address,
      postalCode: postalCode ?? this.postalCode,
      gpsLatitude: gpsLatitude ?? this.gpsLatitude,
      gpsLongitude: gpsLongitude ?? this.gpsLongitude,
    );
  }

  factory WarehouseLocationModel.fromJson(Map<String, dynamic> json) {
    // මෙතනත් return එක අනිවාර්යයි!
    return WarehouseLocationModel(
      country: json['country'] as String? ?? WarehouseConstants.defaultCountry,
      province: json['province'] as String? ?? '',
      district: json['district'] as String? ?? '',
      city: json['city'] as String? ?? '',
      address: json['address'] as String? ?? '',
      postalCode: json['postalCode'] as String? ?? '',
      gpsLatitude: (json['gpsLatitude'] as num?)?.toDouble(),
      gpsLongitude: (json['gpsLongitude'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'country': country,
      'province': province,
      'district': district,
      'city': city,
      'address': address,
      'postalCode': postalCode,
      'gpsLatitude': gpsLatitude,
      'gpsLongitude': gpsLongitude,
    };
  }

  @override
  List<Object?> get props => [
    country,
    province,
    district,
    city,
    address,
    postalCode,
    gpsLatitude,
    gpsLongitude,
  ];
}