// lib/features/settings/domain/models/currency_model.dart

import 'package:equatable/equatable.dart';

/// Represents enterprise currency configuration and exchange settings.
class CurrencyModel extends Equatable {
  final String currencyCode; // e.g., LKR, USD, EUR
  final String currencySymbol; // e.g., Rs, $, €
  final String currencyName;
  final double exchangeRateToBase;
  final bool isBaseCurrency;

  const CurrencyModel({
    required this.currencyCode,
    required this.currencySymbol,
    required this.currencyName,
    required this.exchangeRateToBase,
    this.isBaseCurrency = false,
  });

  CurrencyModel copyWith({
    String? currencyCode,
    String? currencySymbol,
    String? currencyName,
    double? exchangeRateToBase,
    bool? isBaseCurrency,
  }) {
    return CurrencyModel(
      currencyCode: currencyCode ?? this.currencyCode,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      currencyName: currencyName ?? this.currencyName,
      exchangeRateToBase: exchangeRateToBase ?? this.exchangeRateToBase,
      isBaseCurrency: isBaseCurrency ?? this.isBaseCurrency,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'currencyCode': currencyCode,
      'currencySymbol': currencySymbol,
      'currencyName': currencyName,
      'exchangeRateToBase': exchangeRateToBase,
      'isBaseCurrency': isBaseCurrency,
    };
  }

  factory CurrencyModel.fromJson(Map<String, dynamic> json) {
    return CurrencyModel(
      currencyCode: json['currencyCode'] as String? ?? 'LKR',
      currencySymbol: json['currencySymbol'] as String? ?? 'Rs',
      currencyName: json['currencyName'] as String? ?? 'Sri Lankan Rupee',
      exchangeRateToBase: (json['exchangeRateToBase'] as num?)?.toDouble() ?? 1.0,
      isBaseCurrency: json['isBaseCurrency'] as bool? ?? true,
    );
  }

  @override
  List<Object?> get props => [
    currencyCode,
    currencySymbol,
    currencyName,
    exchangeRateToBase,
    isBaseCurrency,
  ];
}