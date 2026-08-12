// lib/features/categories/domain/models/attribute_group.dart

import 'package:equatable/equatable.dart';

/// Immutable Enterprise Attribute Group model for organizing dynamic attributes.
class AttributeGroupModel extends Equatable {
  final String groupId;
  final String groupCode;
  final String groupNameEnglish;
  final String groupNameSinhala;
  final String groupNameTamil;
  final int displayOrder;
  final bool isActive;

  const AttributeGroupModel({
    required this.groupId,
    required this.groupCode,
    required this.groupNameEnglish,
    required this.groupNameSinhala,
    required this.groupNameTamil,
    this.displayOrder = 0,
    this.isActive = true,
  });

  AttributeGroupModel copyWith({
    String? groupId,
    String? groupCode,
    String? groupNameEnglish,
    String? groupNameSinhala,
    String? groupNameTamil,
    int? displayOrder,
    bool? isActive,
  }) {
    return AttributeGroupModel(
      groupId: groupId ?? this.groupId,
      groupCode: groupCode ?? this.groupCode,
      groupNameEnglish: groupNameEnglish ?? this.groupNameEnglish,
      groupNameSinhala: groupNameSinhala ?? this.groupNameSinhala,
      groupNameTamil: groupNameTamil ?? this.groupNameTamil,
      displayOrder: displayOrder ?? this.displayOrder,
      isActive: isActive ?? this.isActive,
    );
  }

  factory AttributeGroupModel.fromJson(Map<String, dynamic> json) {
    return AttributeGroupModel(
      groupId: json['groupId'] as String? ?? '',
      groupCode: json['groupCode'] as String? ?? '',
      groupNameEnglish: json['groupNameEnglish'] as String? ?? '',
      groupNameSinhala: json['groupNameSinhala'] as String? ?? '',
      groupNameTamil: json['groupNameTamil'] as String? ?? '',
      displayOrder: json['displayOrder'] as int? ?? 0,
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'groupId': groupId,
      'groupCode': groupCode,
      'groupNameEnglish': groupNameEnglish,
      'groupNameSinhala': groupNameSinhala,
      'groupNameTamil': groupNameTamil,
      'displayOrder': displayOrder,
      'isActive': isActive,
    };
  }

  @override
  List<Object?> get props => [
    groupId,
    groupCode,
    groupNameEnglish,
    groupNameSinhala,
    groupNameTamil,
    displayOrder,
    isActive,
  ];
}