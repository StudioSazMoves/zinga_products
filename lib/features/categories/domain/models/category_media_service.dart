// lib/features/categories/domain/models/category_icon_model.dart

import 'package:equatable/equatable.dart';

enum IconType { svg, png, material }

/// Immutable Enterprise Icon Model supporting SVG, PNG, and Material UI identifiers.
class CategoryIconModel extends Equatable {
  final String iconId;
  final String url;
  final String storagePath;
  final IconType iconType;
  final String? svgContent;
  final String? colorHex;

  const CategoryIconModel({
    required this.iconId,
    required this.url,
    required this.storagePath,
    required this.iconType,
    this.svgContent,
    this.colorHex,
  });

  CategoryIconModel copyWith({
    String? iconId,
    String? url,
    String? storagePath,
    IconType? iconType,
    String? svgContent,
    String? colorHex,
  }) {
    return CategoryIconModel(
      iconId: iconId ?? this.iconId,
      url: url ?? this.url,
      storagePath: storagePath ?? this.storagePath,
      iconType: iconType ?? this.iconType,
      svgContent: svgContent ?? this.svgContent,
      colorHex: colorHex ?? this.colorHex,
    );
  }

  factory CategoryIconModel.fromJson(Map<String, dynamic> json) {
    return CategoryIconModel(
      iconId: json['iconId'] as String? ?? '',
      url: json['url'] as String? ?? '',
      storagePath: json['storagePath'] as String? ?? '',
      iconType: IconType.values.firstWhere(
            (e) => e.name == json['iconType'],
        orElse: () => IconType.svg,
      ),
      svgContent: json['svgContent'] as String?,
      colorHex: json['colorHex'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'iconId': iconId,
      'url': url,
      'storagePath': storagePath,
      'iconType': iconType.name,
      'svgContent': svgContent,
      'colorHex': colorHex,
    };
  }

  @override
  List<Object?> get props => [iconId, url, storagePath, iconType, svgContent, colorHex];
}