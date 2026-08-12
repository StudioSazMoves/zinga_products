// lib/core/optimization/memory_optimizer.dart

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';

/// Enterprise Memory Management and Leak Prevention Optimizer.
class MemoryOptimizer {
  const MemoryOptimizer._();

  /// Cleans up image cache and disposes unused raster resources.
  static void clearImageCache() {
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
    if (kDebugMode) {
      debugPrint('Image cache purged to optimize memory footprint.');
    }
  }
}