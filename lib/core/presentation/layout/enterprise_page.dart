// lib/core/layout/enterprise_page.dart

import 'package:flutter/material.dart';
import 'page_header.dart';
import 'page_container.dart';

/// A complete page layout wrapper that combines Header and Content
/// with built-in scrolling and responsiveness.
class EnterprisePage extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<Widget>? headerActions;
  final Widget content;
  final bool isScrollable;

  const EnterprisePage({
    super.key,
    required this.title,
    this.subtitle,
    this.headerActions,
    required this.content,
    this.isScrollable = true,
  });

  @override
  Widget build(BuildContext context) {
    final pageContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PageHeader(
          title: title,
          subtitle: subtitle,
          actions: headerActions,
        ),
        if (isScrollable)
          content // If scrollable, parent will handle scrolling
        else
          Expanded(child: content), // If not scrollable, expand to fill
      ],
    );

    return Scaffold(
      backgroundColor: Colors.transparent, // Inherits surface color from EnterpriseScaffold
      body: isScrollable
          ? SingleChildScrollView(
        child: PageContainer(
          child: pageContent,
        ),
      )
          : PageContainer(
        child: pageContent,
      ),
    );
  }
}