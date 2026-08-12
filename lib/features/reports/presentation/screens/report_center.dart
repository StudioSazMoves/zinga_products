// lib/features/reports/presentation/screens/report_center.dart

import 'package:flutter/material.dart';
import '../../domain/models/report_category_model.dart';
import '../../data/services/report_export_service.dart';

/// Central Enterprise Report Hub for ZINGA PRODUCTS ERP.
class ReportCenterScreen extends StatefulWidget {
  const ReportCenterScreen({super.key});

  @override
  State<ReportCenterScreen> createState() => _ReportCenterScreenState();
}

class _ReportCenterScreenState extends State<ReportCenterScreen> {
  final List<ReportCategoryModel> _categories = const [
    ReportCategoryModel(categoryId: 'INV', categoryName: 'Inventory Reports', description: 'Stock Valuation, Expiry & Low Stock monitoring', iconName: 'inventory'),
    ReportCategoryModel(categoryId: 'SAL', categoryName: 'Sales Reports', description: 'Daily, Monthly, and POS transaction summaries', iconName: 'point_of_sale'),
    ReportCategoryModel(categoryId: 'PUR', categoryName: 'Purchase Reports', description: 'Purchase orders and supplier acquisitions', iconName: 'shopping_cart'),
    ReportCategoryModel(categoryId: 'MFG', categoryName: 'Manufacturing Reports', description: 'Production batches, yields, and wastage analysis', iconName: 'precision_manufacturing'),
    ReportCategoryModel(categoryId: 'FIN', categoryName: 'Finance Reports', description: 'Profit & Loss, Cash Flow, and Ledger audits', iconName: 'account_balance'),
  ];

  String _selectedCategory = 'INV';
  bool _isGenerating = false;

  void _generateExport(String format, String reportTitle) async {
    setState(() => _isGenerating = true);
    try {
      final dummyData = [
        {'Item': 'Zinga Tonic', 'Qty': 45, 'Value': 56250.0},
        {'Item': 'Pain Oil', 'Qty': 30, 'Value': 25500.0},
      ];

      if (format == 'PDF') {
        await ReportExportService.exportToPdf(reportTitle: reportTitle, data: dummyData);
      } else if (format == 'CSV') {
        await ReportExportService.exportToCsv(reportTitle: reportTitle, data: dummyData);
      } else if (format == 'EXCEL') {
        await ReportExportService.exportToExcel(reportTitle: reportTitle, data: dummyData);
      } else {
        await ReportExportService.directPrint(reportTitle: reportTitle, formattedContent: 'Report Content');
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$reportTitle exported successfully via $format!')),
        );
      }
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ZINGA PRODUCTS - Enterprise Report Center'),
      ),
      body: Row(
        children: [
          Expanded(
            flex: 1,
            child: Container(
              color: Colors.grey.shade50,
              child: ListView.builder(
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final isSelected = cat.categoryId == _selectedCategory;
                  return ListTile(
                    selected: isSelected,
                    selectedTileColor: Colors.teal.withValues(alpha: 0.1),
                    leading: const Icon(Icons.folder_open, color: Colors.teal),
                    title: Text(cat.categoryName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    subtitle: Text(cat.description, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11)),
                    onTap: () => setState(() => _selectedCategory = cat.categoryId),
                  );
                },
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Available Reports in Selected Module', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Expanded(
                    child: ListView(
                      children: [
                        _buildReportTile(
                          title: 'Stock Valuation Report',
                          subtitle: 'Comprehensive inventory worth calculation across warehouses',
                        ),
                        _buildReportTile(
                          title: 'Expiry & Batch Tracking Report',
                          subtitle: 'FEFO / FIFO tracking and near-expiry raw materials',
                        ),
                        _buildReportTile(
                          title: 'Low Stock Alert Report',
                          subtitle: 'Items falling below enterprise minimum threshold',
                        ),
                        _buildReportTile(
                          title: 'Profit & Loss Statement',
                          subtitle: 'Net income, revenue, and manufacturing cost breakdown',
                        ),
                        _buildReportTile(
                          title: 'Cash Flow Analysis Report',
                          subtitle: 'Cash drawer balances and corporate bank liquidity',
                        ),
                      ],
                    ),
                  ),
                  if (_isGenerating) const LinearProgressIndicator(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReportTile({required String title, required String subtitle}) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: Wrap(
          spacing: 6,
          children: [
            OutlinedButton(
              onPressed: () => _generateExport('PDF', title),
              child: const Text('PDF'),
            ),
            OutlinedButton(
              onPressed: () => _generateExport('CSV', title),
              child: const Text('CSV'),
            ),
            OutlinedButton(
              onPressed: () => _generateExport('EXCEL', title),
              child: const Text('Excel'),
            ),
            IconButton(
              icon: const Icon(Icons.print, color: Colors.teal),
              onPressed: () => _generateExport('Print', title),
            ),
          ],
        ),
      ),
    );
  }
}