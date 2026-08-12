// lib/features/products/presentation/widgets/product_table.dart

import 'package:flutter/material.dart';
import '../../domain/models/product_model.dart';
import '../../domain/models/product_status.dart';

class ProductTable extends StatelessWidget {
  final List<ProductModel> products;
  final Function(ProductModel) onViewDetails;
  final Function(ProductModel) onEdit;
  final Function(String) onDelete;
  final Function(ProductModel) onDuplicate;

  const ProductTable({
    super.key,
    required this.products,
    required this.onViewDetails,
    required this.onEdit,
    required this.onDelete,
    required this.onDuplicate,
  });

  Color _getStatusColor(ProductStatus status) {
    switch (status) {
      case ProductStatus.active: return Colors.green;
      case ProductStatus.draft: return Colors.grey;
      case ProductStatus.outOfStock: return Colors.red;
      case ProductStatus.archived: return Colors.orange;
      case ProductStatus.discontinued: return Colors.brown;
      default: return Colors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingTextStyle: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
          dataRowMaxHeight: 64,
          columns: const [
            DataColumn(label: Text('Product')),
            DataColumn(label: Text('SKU')),
            DataColumn(label: Text('Brand')),
            DataColumn(label: Text('Variants')),
            DataColumn(label: Text('Status')),
            DataColumn(label: Text('Actions')),
          ],
          rows: products.map((product) {
            final statusColor = _getStatusColor(product.status);

            return DataRow(
              cells: [
                DataCell(
                  InkWell(
                    onTap: () => onViewDetails(product),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(Icons.image_outlined, size: 20),
                        ),
                        const SizedBox(width: 12),
                        SizedBox(
                          width: 200,
                          child: Text(
                            product.productNameEnglish,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                DataCell(Text(product.sku)),
                DataCell(Text(product.brand)),
                DataCell(Text('${product.variants.length}')),
                DataCell(
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      product.status.name.toUpperCase(),
                      style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                DataCell(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, size: 20),
                        tooltip: 'Edit',
                        onPressed: () => onEdit(product),
                      ),
                      PopupMenuButton<String>(
                        icon: const Icon(Icons.more_vert, size: 20),
                        onSelected: (value) {
                          if (value == 'duplicate') onDuplicate(product);
                          if (value == 'delete') onDelete(product.productId);
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(value: 'duplicate', child: Text('Duplicate')),
                          const PopupMenuDivider(),
                          PopupMenuItem(
                            value: 'delete',
                            child: Text('Delete', style: TextStyle(color: theme.colorScheme.error)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}