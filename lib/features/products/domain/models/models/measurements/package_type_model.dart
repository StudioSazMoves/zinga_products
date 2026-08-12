// lib/features/products/domain/models/measurements/package_type_model.dart

import 'package:equatable/equatable.dart';

/// Defines the category of the packaging for logistics and pricing.
enum PackageCategory { retail, wholesale, export, bulk }

/// Represents the physical packaging of a product variant.
class PackageTypeModel extends Equatable {
  final String packageId;
  final String name; // e.g., "Stand-up Kraft Pouch", "Export Master Carton"
  final PackageCategory category;
  final String? material; // e.g., "Kraft Paper", "PET", "Corrugated Board"

  const PackageTypeModel({
    required this.packageId,
    required this.name,
    required this.category,
    this.material,
  });

  PackageTypeModel copyWith({
    String? packageId,
    String? name,
    PackageCategory? category,
    String? material,
  }) {
    return PackageTypeModel(
      packageId: packageId ?? this.packageId,
      name: name ?? this.name,
      category: category ?? this.category,
      material: material ?? this.material,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'packageId': packageId,
      'name': name,
      'category': category.name,
      'material': material,
    };
  }

  factory PackageTypeModel.fromJson(Map<String, dynamic> json) {
    return PackageTypeModel(
      packageId: json['packageId'] as String? ?? '',
      name: json['name'] as String? ?? '',
      category: PackageCategory.values.firstWhere(
            (e) => e.name == json['category'],
        orElse: () => PackageCategory.retail,
      ),
      material: json['material'] as String?,
    );
  }

  @override
  List<Object?> get props => [packageId, name, category, material];
}