import 'dart:async';

/// Defines the hardware source of the scan.
enum ScannerSource { mobileCamera, hardwarePos }

/// Enterprise Service for scanning Barcodes and QR codes.
/// Supports both Hardware POS scanners (HID Keyboard mode) and Mobile Cameras.
class BarcodeScannerService {
  // Stream to capture continuous fast scans from a physical POS scanner.
  final StreamController<String> _hardwareScannerStreamCtrl = StreamController<String>.broadcast();

  /// Scans a single barcode/QR code based on the requested source.
  Future<String?> scanBarcode({ScannerSource source = ScannerSource.mobileCamera}) async {
    if (source == ScannerSource.mobileCamera) {
      // TODO: Implement mobile camera scanner (e.g., using 'mobile_scanner' package)
      throw UnimplementedError('Mobile camera scanning implementation pending.');
    } else {
      // TODO: Implement POS hardware specific trigger (if applicable for serial devices)
      throw UnimplementedError('POS hardware scanner trigger pending.');
    }
  }

  /// Provides a stream of scanned barcodes from a POS hardware scanner.
  /// Listen to this in the POS Dashboard to instantly add items to the cart.
  Stream<String> get hardwareScannerStream => _hardwareScannerStreamCtrl.stream;

  /// Feeds data into the stream.
  /// This should be called by a Keyboard Listener intercepting the POS scanner input.
  void onHardwareScanReceived(String scannedData) {
    if (scannedData.trim().isNotEmpty) {
      _hardwareScannerStreamCtrl.add(scannedData.trim());
    }
  }

  /// Cleans up resources. Must be called when the service is destroyed.
  void dispose() {
    _hardwareScannerStreamCtrl.close();
  }
}