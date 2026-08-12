// lib/features/settings/domain/models/language_model.dart

import 'package:equatable/equatable.dart';

/// Represents enterprise localization and language configuration.
class LanguageModel extends Equatable {
  final String languageCode; // e.g., en, si, ta
  final String languageName; // e.g., English, Sinhala, Tamil
  final String countryCode;
  final bool isDefault;

  const LanguageModel({
    required this.languageCode,
    required this.languageName,
    required this.countryCode,
    this.isDefault = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'languageCode': languageCode,
      'languageName': languageName,
      'countryCode': countryCode,
      'isDefault': isDefault,
    };
  }

  factory LanguageModel.fromJson(Map<String, dynamic> json) {
    return LanguageModel(
      languageCode: json['languageCode'] as String? ?? 'en',
      languageName: json['languageName'] as String? ?? 'English',
      countryCode: json['countryCode'] as String? ?? 'US',
      isDefault: json['isDefault'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [languageCode, languageName, countryCode, isDefault];
}