import 'package:equatable/equatable.dart';
import 'category_status.dart';
import 'category_type.dart';
import 'category_image.dart';

/// Comprehensive Enterprise Category Model for ZINGA PRODUCTS ERP.
/// Designed with multi-lingual support (EN, SI, TA), multi-channel visibility,
/// operational permissions, and complete audit trail readiness.
class CategoryModel extends Equatable {
  final String categoryId;
  final String categoryCode;
  final String categoryNameEnglish;
  final String categoryNameSinhala;
  final String categoryNameTamil;
  final String? description;
  final String? parentCategoryId;
  final int categoryLevel;
  final int displayOrder;
  final String? categoryColor;
  final String? categoryIcon;
  final CategoryImageModel? categoryBanner;
  final CategoryImageModel? categoryThumbnail;
  final CategoryImageModel? categoryImage;
  final CategoryStatus status;
  final CategoryType categoryType;
  final bool isFeatured;

  // Channel Visibility Flags
  final bool isVisibleOnWebsite;
  final bool isVisibleOnPos;
  final bool isVisibleOnMobileApp;

  // Operational Permission Flags
  final bool allowOnlineOrders;
  final bool allowManufacturing;
  final bool allowWholesale;
  final bool allowExport;

  // SEO Optimization
  final String? seoTitle;
  final String? seoDescription;
  final List<String> seoKeywords;

  // Audit Trail & Metadata
  final String createdBy;
  final String updatedBy;
  final DateTime createdDate;
  final DateTime updatedDate;

  const CategoryModel({
    required this.categoryId,
    required this.categoryCode,
    required this.categoryNameEnglish,
    required this.categoryNameSinhala,
    required this.categoryNameTamil,
    this.description,
    this.parentCategoryId,
    this.categoryLevel = 0,
    this.displayOrder = 0,
    this.categoryColor,
    this.categoryIcon,
    this.categoryBanner,
    this.categoryThumbnail,
    this.categoryImage,
    this.status = CategoryStatus.active,
    this.categoryType = CategoryType.mainCategory,
    this.isFeatured = false,
    this.isVisibleOnWebsite = true,
    this.isVisibleOnPos = true,
    this.isVisibleOnMobileApp = true,
    this.allowOnlineOrders = true,
    this.allowManufacturing = false,
    this.allowWholesale = true,
    this.allowExport = false,
    this.seoTitle,
    this.seoDescription,
    this.seoKeywords = const [],
    required this.createdBy,
    required this.updatedBy,
    required this.createdDate,
    required this.updatedDate,
  });

  CategoryModel copyWith({
    String? categoryId,
    String? categoryCode,
    String? categoryNameEnglish,
    String? categoryNameSinhala,
    String? categoryNameTamil,
    String? description,
    String? parentCategoryId,
    int? categoryLevel,
    int? displayOrder,
    String? categoryColor,
    String? categoryIcon,
    CategoryImageModel? categoryBanner,
    CategoryImageModel? categoryThumbnail,
    CategoryImageModel? categoryImage,
    CategoryStatus? status,
    CategoryType? categoryType,
    bool? isFeatured,
    bool? isVisibleOnWebsite,
    bool? isVisibleOnPos,
    bool? isVisibleOnMobileApp,
    bool? allowOnlineOrders,
    bool? allowManufacturing,
    bool? allowWholesale,
    bool? allowExport,
    String? seoTitle,
    String? seoDescription,
    List<String>? seoKeywords,
    String? createdBy,
    String? updatedBy,
    DateTime? createdDate,
    DateTime? updatedDate,
  }) {
    return CategoryModel(
      categoryId: categoryId ?? this.categoryId,
      categoryCode: categoryCode ?? this.categoryCode,
      categoryNameEnglish: categoryNameEnglish ?? this.categoryNameEnglish,
      categoryNameSinhala: categoryNameSinhala ?? this.categoryNameSinhala,
      categoryNameTamil: categoryNameTamil ?? this.categoryNameTamil,
      description: description ?? this.description,
      parentCategoryId: parentCategoryId ?? this.parentCategoryId,
      categoryLevel: categoryLevel ?? this.categoryLevel,
      displayOrder: displayOrder ?? this.displayOrder,
      categoryColor: categoryColor ?? this.categoryColor,
      categoryIcon: categoryIcon ?? this.categoryIcon,
      categoryBanner: categoryBanner ?? this.categoryBanner,
      categoryThumbnail: categoryThumbnail ?? this.categoryThumbnail,
      categoryImage: categoryImage ?? this.categoryImage,
      status: status ?? this.status,
      categoryType: categoryType ?? this.categoryType,
      isFeatured: isFeatured ?? this.isFeatured,
      isVisibleOnWebsite: isVisibleOnWebsite ?? this.isVisibleOnWebsite,
      isVisibleOnPos: isVisibleOnPos ?? this.isVisibleOnPos,
      isVisibleOnMobileApp: isVisibleOnMobileApp ?? this.isVisibleOnMobileApp,
      allowOnlineOrders: allowOnlineOrders ?? this.allowOnlineOrders,
      allowManufacturing: allowManufacturing ?? this.allowManufacturing,
      allowWholesale: allowWholesale ?? this.allowWholesale,
      allowExport: allowExport ?? this.allowExport,
      seoTitle: seoTitle ?? this.seoTitle,
      seoDescription: seoDescription ?? this.seoDescription,
      seoKeywords: seoKeywords ?? this.seoKeywords,
      createdBy: createdBy ?? this.createdBy,
      updatedBy: updatedBy ?? this.updatedBy,
      createdDate: createdDate ?? this.createdDate,
      updatedDate: updatedDate ?? this.updatedDate,
    );
  }

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      categoryId: json['categoryId'] as String? ?? '',
      categoryCode: json['categoryCode'] as String? ?? '',
      categoryNameEnglish: json['categoryNameEnglish'] as String? ?? '',
      categoryNameSinhala: json['categoryNameSinhala'] as String? ?? '',
      categoryNameTamil: json['categoryNameTamil'] as String? ?? '',
      description: json['description'] as String?,
      parentCategoryId: json['parentCategoryId'] as String?,
      categoryLevel: json['categoryLevel'] as int? ?? 0,
      displayOrder: json['displayOrder'] as int? ?? 0,
      categoryColor: json['categoryColor'] as String?,
      categoryIcon: json['categoryIcon'] as String?,
      categoryBanner: json['categoryBanner'] != null
          ? CategoryImageModel.fromJson(json['categoryBanner'] as Map<String, dynamic>)
          : null,
      categoryThumbnail: json['categoryThumbnail'] != null
          ? CategoryImageModel.fromJson(json['categoryThumbnail'] as Map<String, dynamic>)
          : null,
      categoryImage: json['categoryImage'] != null
          ? CategoryImageModel.fromJson(json['categoryImage'] as Map<String, dynamic>)
          : null,
      status: CategoryStatus.values.firstWhere(
            (e) => e.name == json['status'],
        orElse: () => CategoryStatus.active,
      ),
      categoryType: CategoryType.values.firstWhere(
            (e) => e.name == json['categoryType'],
        orElse: () => CategoryType.mainCategory,
      ),
      isFeatured: json['isFeatured'] as bool? ?? false,
      isVisibleOnWebsite: json['isVisibleOnWebsite'] as bool? ?? true,
      isVisibleOnPos: json['isVisibleOnPos'] as bool? ?? true,
      isVisibleOnMobileApp: json['isVisibleOnMobileApp'] as bool? ?? true,
      allowOnlineOrders: json['allowOnlineOrders'] as bool? ?? true,
      allowManufacturing: json['allowManufacturing'] as bool? ?? false,
      allowWholesale: json['allowWholesale'] as bool? ?? true,
      allowExport: json['allowExport'] as bool? ?? false,
      seoTitle: json['seoTitle'] as String?,
      seoDescription: json['seoDescription'] as String?,
      seoKeywords: (json['seoKeywords'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [],
      createdBy: json['createdBy'] as String? ?? 'SYSTEM',
      updatedBy: json['updatedBy'] as String? ?? 'SYSTEM',
      createdDate: json['createdDate'] != null ? DateTime.parse(json['createdDate'] as String) : DateTime.now(),
      updatedDate: json['updatedDate'] != null ? DateTime.parse(json['updatedDate'] as String) : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'categoryId': categoryId,
      'categoryCode': categoryCode,
      'categoryNameEnglish': categoryNameEnglish,
      'categoryNameSinhala': categoryNameSinhala,
      'categoryNameTamil': categoryNameTamil,
      'description': description,
      'parentCategoryId': parentCategoryId,
      'categoryLevel': categoryLevel,
      'displayOrder': displayOrder,
      'categoryColor': categoryColor,
      'categoryIcon': categoryIcon,
      'categoryBanner': categoryBanner?.toJson(),
      'categoryThumbnail': categoryThumbnail?.toJson(),
      'categoryImage': categoryImage?.toJson(),
      'status': status.name,
      'categoryType': categoryType.name,
      'isFeatured': isFeatured,
      'isVisibleOnWebsite': isVisibleOnWebsite,
      'isVisibleOnPos': isVisibleOnPos,
      'isVisibleOnMobileApp': isVisibleOnMobileApp,
      'allowOnlineOrders': allowOnlineOrders,
      'allowManufacturing': allowManufacturing,
      'allowWholesale': allowWholesale,
      'allowExport': allowExport,
      'seoTitle': seoTitle,
      'seoDescription': seoDescription,
      'seoKeywords': seoKeywords,
      'createdBy': createdBy,
      'updatedBy': updatedBy,
      'createdDate': createdDate.toIso8601String(),
      'updatedDate': updatedDate.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
    categoryId,
    categoryCode,
    categoryNameEnglish,
    categoryNameSinhala,
    categoryNameTamil,
    description,
    parentCategoryId,
    categoryLevel,
    displayOrder,
    categoryColor,
    categoryIcon,
    categoryBanner,
    categoryThumbnail,
    categoryImage,
    status,
    categoryType,
    isFeatured,
    isVisibleOnWebsite,
    isVisibleOnPos,
    isVisibleOnMobileApp,
    allowOnlineOrders,
    allowManufacturing,
    allowWholesale,
    allowExport,
    seoTitle,
    seoDescription,
    seoKeywords,
    createdBy,
    updatedBy,
    createdDate,
    updatedDate,
  ];
}