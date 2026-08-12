import 'dart:convert';

/// Domain service specifically for 2D QR Codes.
/// Handles packing and unpacking complex data payloads securely.
class QrService {
  const QrService();

  /// Encodes a stock transfer request into a secure JSON string for QR generation.
  /// A driver can scan this QR to verify the transfer details.
  String encodeTransferPayload({
    required String transferId,
    required String fromWarehouseId,
    required String toWarehouseId,
  }) {
    final Map<String, dynamic> payload = {
      'type': 'STOCK_TRANSFER',
      'tId': transferId,
      'fWh': fromWarehouseId,
      'tWh': toWarehouseId,
      'ts': DateTime.now().millisecondsSinceEpoch,
    };
    return jsonEncode(payload);
  }

  /// Decodes and validates a scanned QR payload.
  /// Returns a Map if valid, or null if the QR is invalid/corrupted.
  Map<String, dynamic>? decodeQrPayload(String scannedData) {
    try {
      final dynamic decoded = jsonDecode(scannedData);

      // Ensure it's a valid Map structure
      if (decoded is! Map<String, dynamic>) {
        return null;
      }

      // Validate minimum enterprise requirements for Zinga ERP QRs
      if (!decoded.containsKey('type') || !decoded.containsKey('ts')) {
        return null;
      }

      return decoded;
    } catch (e) {
      // Invalid JSON or not a Zinga ERP generated QR code
      return null;
    }
  }
}