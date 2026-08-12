// lib/core/optimization/performance_optimizer.dart

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Enterprise Performance Optimization service for Flutter Web, Android, and Windows Desktop.
class PerformanceOptimizer {
  const PerformanceOptimizer._();

  /// Initializes high-performance engine settings and UI rendering hooks.
  static void initializePerformanceHooks() {
    if (kReleaseMode) {
      debugPrintRebuildDirtyWidgets = false;
    }
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }
}