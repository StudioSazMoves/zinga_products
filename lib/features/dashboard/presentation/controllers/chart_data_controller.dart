// lib/features/dashboard/presentation/controllers/chart_data_controller.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';

// සතියේ දවස් 7 ට අදාළ ආදායම් (Revenue) දත්ත
final revenueChartDataProvider = Provider<List<FlSpot>>((ref) {
  return const [
    FlSpot(1, 150000), // සඳුදා
    FlSpot(2, 210000), // අඟහරුවාදා
    FlSpot(3, 180000), // බදාදා
    FlSpot(4, 320000), // බ්‍රහස්පතින්දා
    FlSpot(5, 280000), // සිකුරාදා
    FlSpot(6, 450000), // සෙනසුරාදා
    FlSpot(7, 420000), // ඉරිදා
  ];
});