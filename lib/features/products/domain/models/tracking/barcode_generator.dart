// lib/features/products/domain/services/barcode_generator.dart

/// Generates standard barcode and QR code payloads for manufacturing labeling.
class BarcodeGenerator {
  const BarcodeGenerator._();

  /// Generates a standard GS1 Traceability QR Code payload.
  /// Combines SKU, Batch, and Expiry for Enterprise Scanning.
  static String generateTraceabilityQR({
    required String sku,
    required String batchNumber,
    required DateTime expiryDate,
  }) {
    final formattedDate = "${expiryDate.year}${expiryDate.month.toString().padLeft(2, '0')}${expiryDate.day.toString().padLeft(2, '0')}";
    // GS1 Application Identifiers: (01) GTIN/SKU, (10) Batch, (17) Expiry
    return "01$sku|10$batchNumber|17$formattedDate";
  }

  /// Calculates the checksum digit for a 12-digit EAN base and returns the full 13-digit EAN.
  static String generateEAN13(String base12Digits) {
    if (base12Digits.length != 12 || int.tryParse(base12Digits) == null) {
      throw ArgumentError('Base must be exactly 12 numeric digits.');
    }

    int sum = 0;
    for (int i = 0; i < 12; i++) {
      int digit = int.parse(base12Digits[i]);
      sum += (i % 2 == 0) ? digit : digit * 3;
    }

    int checkDigit = (10 - (sum % 10)) % 10;
    return "$base12Digits$checkDigit";
  }
}