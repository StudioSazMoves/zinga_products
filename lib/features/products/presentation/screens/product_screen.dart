// lib/features/products/presentation/screens/product_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/product_list_provider.dart';
import '../providers/product_search_provider.dart';
import '../providers/product_provider.dart';
import '../../domain/models/product_model.dart';
import '../widgets/product_table.dart';
import '../widgets/product_card.dart';
import '../widgets/product_form.dart';
import '../widgets/product_details_dialog.dart';

class ProductScreen extends ConsumerStatefulWidget {
  const ProductScreen({super.key});

  @override
  ConsumerState<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends ConsumerState<ProductScreen> {
  bool _isTableView = true;

  void _openForm([ProductModel? product]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: FractionallySizedBox(
          heightFactor: 0.85,
          child: ProductForm(
            initialProduct: product,
            onSubmit: (newProduct) {
              Navigator.pop(context);
              if (product == null) {
                ref.read(productProvider.notifier).createProduct(newProduct);
              } else {
                ref.read(productProvider.notifier).updateProduct(newProduct);
              }
            },
          ),
        ),
      ),
    );
  }

  void _showDetails(ProductModel product) {
    showDialog(
      context: context,
      builder: (context) => ProductDetailsDialog(
        product: product,
        onEdit: () {
          Navigator.pop(context);
          _openForm(product);
        },
        onArchive: () {
          Navigator.pop(context);
          // Add archive logic here
        },
        onDuplicate: () {
          Navigator.pop(context);
          ref.read(productProvider.notifier).duplicateProduct(product.productId, '${product.sku}-COPY', 'AdminUser');
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final productListAsync = ref.watch(productListProvider);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: const Text('Products Master'),
        actions: [
          IconButton(
            icon: Icon(_isTableView ? Icons.grid_view : Icons.table_chart),
            tooltip: 'Toggle View',
            onPressed: () => setState(() => _isTableView = !_isTableView),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: () => ref.read(productListProvider.notifier).refresh(),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: 'Search products by name or SKU...',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (val) => ref.read(productSearchProvider.notifier).updateQuery(val),
                  ),
                ),
                const SizedBox(width: 16),
                FilledButton.icon(
                  onPressed: () => _openForm(),
                  icon: const Icon(Icons.add),
                  label: const Text('New Product'),
                ),
              ],
            ),
          ),
          Expanded(
            child: productListAsync.when(
              data: (products) {
                if (products.isEmpty) {
                  return const Center(child: Text('No products found.'));
                }

                if (_isTableView) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: ProductTable(
                      products: products,
                      onViewDetails: _showDetails,
                      onEdit: _openForm,
                      onDelete: (id) => ref.read(productProvider.notifier).deleteProduct(id, 'AdminUser'),
                      onDuplicate: (p) => ref.read(productProvider.notifier).duplicateProduct(p.productId, '${p.sku}-COPY', 'AdminUser'),
                    ),
                  );
                } else {
                  return GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 320,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 0.85,
                    ),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final product = products[index];
                      return ProductCard(
                        product: product,
                        onTap: () => _showDetails(product),
                        onEdit: () => _openForm(product),
                        onDelete: () => ref.read(productProvider.notifier).deleteProduct(product.productId, 'AdminUser'),
                        onDuplicate: () => ref.read(productProvider.notifier).duplicateProduct(product.productId, '${product.sku}-COPY', 'AdminUser'),
                      );
                    },
                  );
                }
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(child: Text('Error: $err', style: TextStyle(color: theme.colorScheme.error))),
            ),
          ),
        ],
      ),
    );
  }
}