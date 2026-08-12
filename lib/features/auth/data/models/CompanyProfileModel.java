class CompanyProfileModel {
  final String companyId;
  final String companyName;
  final String? registrationNumber;
  final String? taxNumber;
  final String? address;
  final String? contactNumber;
  final String? email;
  final String? website;
  final String? logoUrl;
  final DateTime? establishedDate;

  const CompanyProfileModel({
    required this.companyId,
    required this.companyName,
    this.registrationNumber,
    this.taxNumber,
    this.address,
    this.contactNumber,
    this.email,
    this.website,
    this.logoUrl,
    this.establishedDate,
  });

  factory CompanyProfileModel.fromJson(Map<String, dynamic> json) {
    return CompanyProfileModel(
      companyId: json['companyId'] as String,
      companyName: json['companyName'] as String,
      registrationNumber: json['registrationNumber'] as String?,
      taxNumber: json['taxNumber'] as String?,
      address: json['address'] as String?,
      contactNumber: json['contactNumber'] as String?,
      email: json['email'] as String?,
      website: json['website'] as String?,
      logoUrl: json['logoUrl'] as String?,
      establishedDate: json['establishedDate'] != null 
          ? DateTime.parse(json['establishedDate'] as String) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'companyId': companyId,
      'companyName': companyName,
      'registrationNumber': registrationNumber,
      'taxNumber': taxNumber,
      'address': address,
      'contactNumber': contactNumber,
      'email': email,
      'website': website,
      'logoUrl': logoUrl,
      'establishedDate': establishedDate?.toIso8601String(),
    };
  }

  CompanyProfileModel copyWith({
    String? companyId,
    String? companyName,
    String? registrationNumber,
    String? taxNumber,
    String? address,
    String? contactNumber,
    String? email,
    String? website,
    String? logoUrl,
    DateTime? establishedDate,
  }) {
    return CompanyProfileModel(
      companyId: companyId ?? this.companyId,
      companyName: companyName ?? this.companyName,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      taxNumber: taxNumber ?? this.taxNumber,
      address: address ?? this.address,
      contactNumber: contactNumber ?? this.contactNumber,
      email: email ?? this.email,
      website: website ?? this.website,
      logoUrl: logoUrl ?? this.logoUrl,
      establishedDate: establishedDate ?? this.establishedDate,
    );
  }
}