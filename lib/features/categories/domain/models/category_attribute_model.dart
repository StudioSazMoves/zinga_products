// lib/features/categories/domain/models/category_attribute_model.dart

import 'package:equatable/equatable.dart';
import 'attribute_type.dart';
import 'attribute_option.dart';

/// Comprehensive Enterprise Dynamic Category Attribute Model.
/// Supports unlimited attributes, multi-language support (EN, SI, TA), AI readiness,
/// omnichannel configurations (Website, POS, Mobile App), and data export compatibility.
class CategoryAttributeModel extends Equatable {
  final String attributeId;
  final String attributeCode;
  final String attributeNameEnglish;
  final String attributeNameSinhala;
  final String attributeNameTamil;
  final String? description;
  final String categoryId;
  final String? groupId;
  final AttributeType attributeType;

  final List<AttributeOptionModel> options;

  // Validation Rules & Constraints
  final bool isRequired;
  final num? minValue;
  final num? maxValue;
  final int? maxLength;
  final String? regexPattern;
  final String? defaultValue;

  // Enterprise Flags & Omnichannel Readiness
  final bool isFilterable;
  final bool isSearchable;
  final bool isExportable;
  final bool isAIFriendly;
  final bool isVisibleOnWebsite;
  final bool isVisibleOnPos;
  final bool isVisibleOnMobileApp;

  final int displayOrder;

  // Audit Trail
  final String createdBy;
  final String updatedBy;
  final DateTime createdDate;
  final DateTime updatedDate;

  const CategoryAttributeModel({
    required this.attributeId,
    required this.attributeCode,
    required this.attributeNameEnglish,
    required this.attributeNameSinhala,
    required this.attributeNameTamil,
    this.description,
    required this.categoryId,
    this.groupId,
    required this.attributeType,
    this.options = const [],
    this.isRequired = false,
    this.minValue,
    this.maxValue,
    this.maxLength,
    this.regexPattern,
    this.defaultValue,
    this.isFilterable = true,
    this.isSearchable = true,
    this.isExportable = true,
    this.isAIFriendly = true,
    this.isVisibleOnWebsite = true,
    this.isVisibleOnPos = true,
    this.isVisibleOnMobileApp = true,
    this.displayOrder = 0,
    required this.createdBy,
    required this.updatedBy,
    required this.createdDate,
    required this.updatedDate,
  });

  CategoryAttributeModel copyWith({
    String? attributeId,
    String? attributeCode,
    String? attributeNameEnglish,
    String? attributeNameSinhala,
    String? attributeNameTamil,
    String? description,
    String? categoryId,
    String? groupId,
    bool clearGroupId = false,
    AttributeType? attributeType,
    List<AttributeOptionModel>? options,
    bool? isRequired,
    num? minValue,
    bool clearMinValue = false,
    num? maxValue,
    bool clearMaxValue = false,
    int? maxLength,
    bool clearMaxLength = false,
    String? regexPattern,
    bool clearRegexPattern = false,
    String? defaultValue,
    bool clearDefaultValue = false,
    bool? isFilterable,
    bool? isSearchable,
    bool? isExportable,
    bool? isAIFriendly,
    bool? isVisibleOnWebsite,
    bool? isVisibleOnPos,
    bool? isVisibleOnMobileApp,
    int? displayOrder,
    String? createdBy,
    String? updatedBy,
    DateTime? createdDate,
    DateTime? updatedDate,
  }) {
    return CategoryAttributeModel(
      attributeId: attributeId ?? this.attributeId,
      attributeCode: attributeCode ?? this.attributeCode,
      attributeNameEnglish: attributeNameEnglish ?? this.attributeNameEnglish,
      attributeNameSinhala: attributeNameSinhala ?? this.attributeNameSinhala,
      attributeNameTamil: attributeNameTamil ?? this.attributeNameTamil,
      description: description ?? this.description,
      categoryId: categoryId ?? this.categoryId,
      groupId: clearGroupId ? null : (groupId ?? this.groupId),
      attributeType: attributeType ?? this.attributeType,
      options: options ?? this.options,
      isRequired: isRequired ?? this.isRequired,
      minValue: clearMinValue ? null : (minValue ?? this.minValue),
      maxValue: clearMaxValue ? null : (maxValue ?? this.maxValue),
      maxLength: clearMaxLength ? null : (maxLength ?? this.maxLength),
      regexPattern: clearRegexPattern ? null : (regexPattern ?? this.regexPattern),
      defaultValue: clearDefaultValue ? null : (defaultValue ?? this.defaultValue),
      isFilterable: isFilterable ?? this.isFilterable,
      isSearchable: isSearchable ?? this.isSearchable,
      isExportable: isExportable ?? this.isExportable,
      isAIFriendly: isAIFriendly ?? this.isAIFriendly,
      isVisibleOnWebsite: isVisibleOnWebsite ?? this.isVisibleOnWebsite,
      isVisibleOnPos: isVisibleOnPos ?? this.isVisibleOnPos,
      isVisibleOnMobileApp: isVisibleOnMobileApp ?? this.isVisibleOnMobileApp,
      displayOrder: displayOrder ?? this.displayOrder,
      createdBy: createdBy ?? this.createdBy,
      updatedBy: updatedBy ?? this.updatedBy,
      createdDate: createdDate ?? this.createdDate,
      updatedDate: updatedDate ?? this.updatedDate,
    );
  }

  factory CategoryAttributeModel.fromJson(Map<String, dynamic> json) {
    return CategoryAttributeModel(
      attributeId: json['attributeId'] as String? ?? '',
      attributeCode: json['attributeCode'] as String? ?? '',
      attributeNameEnglish: json['attributeNameEnglish'] as String? ?? '',
      attributeNameSinhala: json['attributeNameSinhala'] as String? ?? '',
      attributeNameTamil: json['attributeNameTamil'] as String? ?? '',
      description: json['description'] as String?,
      categoryId: json['categoryId'] as String? ?? '',
      groupId: json['groupId'] as String?,
      attributeType: AttributeType.values.firstWhere(
            (e) => e.name == json['attributeType'],
        orElse: () => AttributeType.text,
      ),
      options: (json['options'] as List<dynamic>?)
          ?.map((e) => AttributeOptionModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
          const [],
      isRequired: json['isRequired'] as bool? ?? false,
      minValue: json['minValue'] as num?,
      maxValue: json['maxValue'] as num?,
      maxLength: json['maxLength'] as int?,
      regexPattern: json['regexPattern'] as String?,
      defaultValue: json['defaultValue'] as String?,
      isFilterable: json['isFilterable'] as bool? ?? true,
      isSearchable: json['isSearchable'] as bool? ?? true,
      isExportable: json['isExportable'] as bool? ?? true,
      isAIFriendly: json['isAIFriendly'] as bool? ?? true,
      isVisibleOnWebsite: json['isVisibleOnWebsite'] as bool? ?? true,
      isVisibleOnPos: json['isVisibleOnPos'] as bool? ?? true,
      isVisibleOnMobileApp: json['isVisibleOnMobileApp'] as bool? ?? true,
      displayOrder: json['displayOrder'] as int? ?? 0,
      createdBy: json['createdBy'] as String? ?? 'SYSTEM',
      updatedBy: json['updatedBy'] as String? ?? 'SYSTEM',
      createdDate: json['createdDate'] != null ? DateTime.parse(json['createdDate'] as String) : DateTime.now(),
      updatedDate: json['updatedDate'] != null ? DateTime.parse(json['updatedDate'] as String) : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'attributeId': attributeId,
      'attributeCode': attributeCode,
      'attributeNameEnglish': attributeNameEnglish,
      'attributeNameSinhala': attributeNameSinhala,
      'attributeNameTamil': attributeNameTamil,
      'description': description,
      'categoryId': categoryId,
      'groupId': groupId,
      'attributeType': attributeType.name,
      'options': options.map((e) => e.toJson()).toList(),
      'isRequired': isRequired,
      'minValue': minValue,
      'maxValue': maxValue,
      'maxLength': maxLength,
      'regexPattern': regexPattern,
      'defaultValue': defaultValue,
      'isFilterable': isFilterable,
      'isSearchable': isSearchable,
      'isExportable': isExportable,
      'isAIFriendly': isAIFriendly,
      'isVisibleOnWebsite': isVisibleOnWebsite,
      'isVisibleOnPos': isVisibleOnPos,
      'isVisibleOnMobileApp': isVisibleOnMobileApp,
      'displayOrder': displayOrder,
      'createdBy': createdBy,
      'updatedBy': updatedBy,
      'createdDate': createdDate.toIso8601String(),
      'updatedDate': updatedDate.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
    attributeId,
    attributeCode,
    attributeNameEnglish,
    attributeNameSinhala,
    attributeNameTamil,
    description,
    categoryId,
    groupId,
    attributeType,
    options,
    isRequired,
    minValue,
    maxValue,
    maxLength,
    regexPattern,
    defaultValue,
    isFilterable,
    isSearchable,
    isExportable,
    isAIFriendly,
    isVisibleOnWebsite,
    isVisibleOnPos,
    isVisibleOnMobileApp,
    displayOrder,
    createdBy,
    updatedBy,
    createdDate,
    updatedDate,
  ];
}