// lib/features/suppliers/domain/models/supplier_constants.dart

/// Enterprise constants for ZINGA PRODUCTS Supplier Management.
class SupplierConstants {
  const SupplierConstants._();

  // Supplier Types
  static const String typeRawMaterial = 'Raw Material Supplier';
  static const String typePackaging = 'Packaging Supplier';
  static const String typeEquipment = 'Equipment Supplier';
  static const String typeExport = 'Export Supplier';
  static const String typeLocal = 'Local Supplier';
  static const String typeInternational = 'International Supplier';
  static const String typeServiceProvider = 'Service Provider';
  static const String typeTransport = 'Transport Supplier';

  // Default Currency
  static const String defaultCurrency = 'LKR';

  // Default Payment Terms
  static const String defaultPaymentTerms = 'Cash on Delivery';
}