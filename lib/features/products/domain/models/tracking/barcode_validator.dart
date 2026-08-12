// lib/features/products/domain/services/barcode_validator.dart

/// Validates and parses scanned barcodes and QR codes from the warehouse scanner.
class BarcodeValidator {
  const BarcodeValidator._();

  /// Validates an EAN-13 barcode using its checksum algorithm.
  static bool isValidEAN13(String barcode) {
    if (barcode.length != 13 || int.tryParse(barcode) == null) return false;

    int sum = 0;
    for (int i = 0; i < 12; i++) {
      int digit = int.parse(barcode[i]);
      sum += (i % 2 == 0) ? digit : digit * 3;
    }

    int calculatedCheckDigit = (10 - (sum % 10)) % 10;
    int actualCheckDigit = int.parse(barcode[12]);

    return calculatedCheckDigit == actualCheckDigit;
  }

  /// Parses a GS1 Traceability QR Code back into a Map of data.
  static Map<String, String>? parseTraceabilityQR(String qrPayload) {
    try {
      final parts = qrPayload.split('|');
      final data = <String, String>{};

      for (var part in parts) {
        if (part.startsWith('01')) data['sku'] = part.substring(2);
        if (part.startsWith('10')) data['batchNumber'] = part.substring(2);
        if (part.startsWith('17')) data['expiryDate'] = part.substring(2);
      }

      return data.isNotEmpty ? data : null;
    } catch (e) {
      return null; // Invalid format
    }
  }
}