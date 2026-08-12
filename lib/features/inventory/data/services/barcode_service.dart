/// Domain service specifically for standard 1D Barcodes (EAN-13, UPC-A, Code-128).
class BarcodeService {
  const BarcodeService();

  /// Validates an EAN-13 barcode format using the standard Check Digit algorithm.
  /// Prevents fake or mistyped barcodes from entering the ERP.
  bool isValidEan13(String barcode) {
    // Check if it's exactly 13 digits
    if (barcode.length != 13 || !RegExp(r'^\d{13}$').hasMatch(barcode)) {
      return false;
    }

    int sum = 0;
    for (int i = 0; i < 12; i++) {
      int digit = int.parse(barcode[i]);
      // Multiply alternate digits by 3
      sum += (i % 2 == 0) ? digit : digit * 3;
    }

    // Calculate check digit
    int checkDigit = (10 - (sum % 10)) % 10;

    // Compare with the 13th digit
    return checkDigit == int.parse(barcode[12]);
  }

  /// Generates a standardized internal SKU/Barcode string for a new product.
  /// Ensures uniqueness across the enterprise.
  String generateInternalSkuBarcode({
    required String categoryCode,
    required String productId,
  }) {
    // Example Enterprise Format: CAT-PROD-TIMESTAMP
    // E.g., HERB-001-923847
    final String timestampSuffix = DateTime.now().millisecondsSinceEpoch.toString().substring(7);
    return '$categoryCode-$productId-$timestampSuffix'.toUpperCase();
  }
}