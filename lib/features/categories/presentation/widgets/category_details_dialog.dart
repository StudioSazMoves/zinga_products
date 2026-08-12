import 'package:flutter/material.dart';
import '../../domain/models/category_model.dart';

class CategoryDetailsDialog extends StatelessWidget {
  final CategoryModel category;
  final VoidCallback onEdit;
  final VoidCallback onArchive;
  final VoidCallback onDuplicate;

  const CategoryDetailsDialog({
    super.key,
    required this.category,
    required this.onEdit,
    required this.onArchive,
    required this.onDuplicate,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 600,
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Category Details', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                ],
              ),
              const Divider(height: 24),
              _buildDetailRow('Category ID', category.categoryId),
              _buildDetailRow('Category Code', category.categoryCode),
              _buildDetailRow('Name (English)', category.categoryNameEnglish),
              _buildDetailRow('Name (Sinhala)', category.categoryNameSinhala),
              _buildDetailRow('Name (Tamil)', category.categoryNameTamil),
              _buildDetailRow('Description', category.description ?? 'N/A'),
              _buildDetailRow('Status', category.status.displayName),
              _buildDetailRow('Type', category.categoryType.displayName),
              _buildDetailRow('Featured', category.isFeatured ? 'Yes' : 'No'),
              _buildDetailRow('SEO Title', category.seoTitle ?? 'N/A'),
              _buildDetailRow('SEO Description', category.seoDescription ?? 'N/A'),
              _buildDetailRow('Created By', category.createdBy),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end, // මෙන්න මෙතන හරස් කළා (MainAxisAlignment.end)
                children: [
                  OutlinedButton.icon(onPressed: onArchive, icon: const Icon(Icons.archive), label: const Text('Archive')),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(onPressed: onDuplicate, icon: const Icon(Icons.copy), label: const Text('Duplicate')),
                  const SizedBox(width: 8),
                  FilledButton.icon(onPressed: onEdit, icon: const Icon(Icons.edit), label: const Text('Edit')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 140, child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey))),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}