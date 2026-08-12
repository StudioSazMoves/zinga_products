// lib/features/dashboard/presentation/widgets/animated_revenue_chart.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../controllers/chart_data_controller.dart';
import '../../../../core/widgets/glass_card.dart';

class AnimatedRevenueChart extends ConsumerStatefulWidget {
  const AnimatedRevenueChart({super.key});

  @override
  ConsumerState<AnimatedRevenueChart> createState() => _AnimatedRevenueChartState();
}

class _AnimatedRevenueChartState extends ConsumerState<AnimatedRevenueChart> {
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        setState(() {
          _isLoaded = true;
        });
      }
    });
  }

  @override
  // 🔴 1. මෙතනින් WidgetRef ref අයින් කළා (ConsumerState ඇතුළේ ref ස්වයංක්‍රීයව ඇත)
  Widget build(BuildContext context) {
    final dataSpots = ref.watch(revenueChartDataProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final gradientColors = [
      isDark ? Colors.tealAccent : Colors.teal.shade400,
      isDark ? Colors.blueAccent : Colors.blue.shade400,
    ];

    return GlassCard(
      height: 350,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Weekly Revenue Overview',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: LineChart(
              LineChartData(
                minX: 1,
                maxX: 7,
                minY: 0,
                maxY: 500000,
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    // 🔴 3. tooltipRoundedRadius අයින් කළා, අලුත් වර්ෂන් එකට ගැලපෙන්න getTooltipColor එකතු කළා
                    getTooltipColor: (touchedSpot) => isDark ? Colors.teal.shade900 : Colors.teal.shade700,
                    getTooltipItems: (touchedSpots) {
                      return touchedSpots.map((LineBarSpot touchedSpot) {
                        return LineTooltipItem(
                          'Rs. ${touchedSpot.y.toInt()}',
                          const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        );
                      }).toList();
                    },
                  ),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: isDark ? Colors.white10 : Colors.black12,
                    strokeWidth: 1,
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      getTitlesWidget: (value, meta) {
                        const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                        if (value.toInt() >= 1 && value.toInt() <= 7) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              days[value.toInt() - 1],
                              style: TextStyle(color: isDark ? Colors.white54 : Colors.black54, fontSize: 12),
                            ),
                          );
                        }
                        return const Text('');
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: _isLoaded ? dataSpots : dataSpots.map((e) => FlSpot(e.x, 0)).toList(),
                    isCurved: true,
                    gradient: LinearGradient(colors: gradientColors),
                    barWidth: 4,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: gradientColors.map((color) => color.withValues(alpha: 0.2)).toList(),
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
              // 🔴 2. අලුත් fl_chart වර්ෂන් එකට අනුව නම් දෙක කෙටි කර ඇත
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeInOutCubic,
            ),
          ),
        ],
      ),
    );
  }
}