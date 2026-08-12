// lib/features/categories/domain/models/attribute_option.dart

import 'package:equatable/equatable.dart';

/// Immutable Enterprise Option model for dropdown, multi-select, and color picker attributes.
class AttributeOptionModel extends Equatable {
  final String optionId;
  final String optionCode;
  final String labelEnglish;
  final String labelSinhala;
  final String labelTamil;
  final String value;
  final String? colorHex;
  final int displayOrder;
  final bool isDefault;

  const AttributeOptionModel({
    required this.optionId,
    required this.optionCode,
    required this.labelEnglish,
    required this.labelSinhala,
    required this.labelTamil,
    required this.value,
    this.colorHex,
    this.displayOrder = 0,
    this.isDefault = false,
  });

  AttributeOptionModel copyWith({
    String? optionId,
    String? optionCode,
    String? labelEnglish,
    String? labelSinhala,
    String? labelTamil,
    String? value,
    String? colorHex,
    int? displayOrder,
    bool? isDefault,
  }) {
    return AttributeOptionModel(
      optionId: optionId ?? this.optionId,
      optionCode: optionCode ?? this.optionCode,
      labelEnglish: labelEnglish ?? this.labelEnglish,
      labelSinhala: labelSinhala ?? this.labelSinhala,
      labelTamil: labelTamil ?? this.labelTamil,
      value: value ?? this.value,
      colorHex: colorHex ?? this.colorHex,
      displayOrder: displayOrder ?? this.displayOrder,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  factory AttributeOptionModel.fromJson(Map<String, dynamic> json) {
    return AttributeOptionModel(
      optionId: json['optionId'] as String? ?? '',
      optionCode: json['optionCode'] as String? ?? '',
      labelEnglish: json['labelEnglish'] as String? ?? '',
      labelSinhala: json['labelSinhala'] as String? ?? '',
      labelTamil: json['labelTamil'] as String? ?? '',
      value: json['value'] as String? ?? '',
      colorHex: json['colorHex'] as String?,
      displayOrder: json['displayOrder'] as int? ?? 0,
      isDefault: json['isDefault'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'optionId': optionId,
      'optionCode': optionCode,
      'labelEnglish': labelEnglish,
      'labelSinhala': labelSinhala,
      'labelTamil': labelTamil,
      'value': value,
      'colorHex': colorHex,
      'displayOrder': displayOrder,
      'isDefault': isDefault,
    };
  }

  @override
  List<Object?> get props => [
    optionId,
    optionCode,
    labelEnglish,
    labelSinhala,
    labelTamil,
    value,
    colorHex,
    displayOrder,
    isDefault,
  ];
}