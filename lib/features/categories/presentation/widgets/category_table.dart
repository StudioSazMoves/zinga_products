import 'package:flutter/material.dart';
import '../../domain/models/category_model.dart';
import '../../domain/models/category_status.dart';

class CategoryTable extends StatelessWidget {
  final List<CategoryModel> categories;
  final Set<String> selectedIds;
  final Function(String) onSelectToggle;
  final Function(CategoryModel) onViewDetails;
  final Function(CategoryModel) onEdit;
  final Function(String) onDelete;

  const CategoryTable({
    super.key,
    required this.categories,
    required this.selectedIds,
    required this.onSelectToggle,
    required this.onViewDetails,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: WidgetStateProperty.all(theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5)),
        columns: const [
          DataColumn(label: Text('Code')),
          DataColumn(label: Text('English Name')),
          DataColumn(label: Text('Sinhala Name')),
          DataColumn(label: Text('Type')),
          DataColumn(label: Text('Status')),
          DataColumn(label: Text('Featured')),
          DataColumn(label: Text('Actions')),
        ],
        rows: categories.map((cat) {
          final isSelected = selectedIds.contains(cat.categoryId);
          return DataRow(
            selected: isSelected,
            onSelectChanged: (_) => onSelectToggle(cat.categoryId),
            cells: [
              DataCell(Text(cat.categoryCode, style: const TextStyle(fontWeight: FontWeight.bold))),
              DataCell(InkWell(onTap: () => onViewDetails(cat), child: Text(cat.categoryNameEnglish))),
              DataCell(Text(cat.categoryNameSinhala)),
              DataCell(Text(cat.categoryType.displayName)),
              DataCell(
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: cat.status == CategoryStatus.active ? Colors.green.withValues(alpha: 0.1) : Colors.orange.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    cat.status.displayName,
                    style: TextStyle(
                      color: cat.status == CategoryStatus.active ? Colors.green : Colors.orange,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              DataCell(Icon(cat.isFeatured ? Icons.check_circle : Icons.cancel, color: cat.isFeatured ? Colors.green : Colors.grey, size: 20)),
              DataCell(
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(icon: const Icon(Icons.visibility_outlined, size: 20), onPressed: () => onViewDetails(cat)),
                    IconButton(icon: const Icon(Icons.edit_outlined, size: 20), onPressed: () => onEdit(cat)),
                    IconButton(icon: const Icon(Icons.delete_outline, size: 20, color: Colors.red), onPressed: () => onDelete(cat.categoryId)),
                  ],
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}