// lib/features/dashboard/presentation/widgets/dashboard_grid.dart

import 'package:flutter/material.dart';

class DashboardGrid extends StatelessWidget {
  final List<Widget> children;
  final double spacing;

  const DashboardGrid({
    super.key,
    required this.children,
    this.spacing = 16.0,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        int crossAxisCount;
        final width = constraints.maxWidth;

        // Breakpoints for Responsive Grid
        if (width >= 1200) {
          crossAxisCount = 4; // Desktop Large
        } else if (width >= 800) {
          crossAxisCount = 3; // Desktop Normal
        } else if (width >= 600) {
          crossAxisCount = 2; // Tablet
        } else {
          crossAxisCount = 1; // Mobile
        }

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: spacing,
            mainAxisSpacing: spacing,
            childAspectRatio: 1.5, // Ratio tuned for premium glass cards
          ),
          itemCount: children.length,
          itemBuilder: (context, index) => children[index],
        );
      },
    );
  }
}