// lib/features/dashboard/presentation/controllers/analytics_controller.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';

final quickAnalyticsProvider = Provider<Map<String, dynamic>>((ref) {
  return {
    'revenue': 'Rs. 124,500.00',
    'orders': 45,
    'lowStock': 12,
  };
});