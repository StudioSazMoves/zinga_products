// lib/features/products/presentation/widgets/product_form.dart

import 'package:flutter/material.dart';
import '../../domain/models/product_model.dart';
import '../../domain/models/product_status.dart';

class ProductForm extends StatefulWidget {
  final ProductModel? initialProduct;
  final Function(ProductModel) onSubmit;

  const ProductForm({super.key, this.initialProduct, required this.onSubmit});

  @override
  State<ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends State<ProductForm> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _skuController;
  late TextEditingController _categoryController;
  late TextEditingController _descController;
  ProductStatus _selectedStatus = ProductStatus.draft;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialProduct?.productNameEnglish ?? '');
    _skuController = TextEditingController(text: widget.initialProduct?.sku ?? '');
    _categoryController = TextEditingController(text: widget.initialProduct?.categoryId ?? '');
    _descController = TextEditingController(text: widget.initialProduct?.description ?? '');
    _selectedStatus = widget.initialProduct?.status ?? ProductStatus.draft;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _skuController.dispose();
    _categoryController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final product = widget.initialProduct?.copyWith(
        productNameEnglish: _nameController.text,
        sku: _skuController.text,
        categoryId: _categoryController.text,
        description: _descController.text,
        status: _selectedStatus,
        updatedBy: 'AdminUser',
        updatedDate: DateTime.now(),
      ) ??
          ProductModel(
            productId: 'PROD_${DateTime.now().millisecondsSinceEpoch}',
            productCode: _skuController.text,
            sku: _skuController.text,
            productNameEnglish: _nameController.text,
            categoryId: _categoryController.text,
            description: _descController.text,
            status: _selectedStatus,
            createdBy: 'AdminUser',
            createdDate: DateTime.now(),
          );
      widget.onSubmit(product);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.initialProduct == null ? 'Create Product' : 'Edit Product',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Product Name (English)', border: OutlineInputBorder()),
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _skuController,
                    decoration: const InputDecoration(labelText: 'SKU', border: OutlineInputBorder()),
                    validator: (v) => v!.isEmpty ? 'Required' : null,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButtonFormField<ProductStatus>(
                    initialValue: _selectedStatus, // FIXED: Using initialValue instead of value
                    decoration: const InputDecoration(labelText: 'Status', border: OutlineInputBorder()),
                    items: ProductStatus.values.map((s) => DropdownMenuItem(value: s, child: Text(s.name.toUpperCase()))).toList(),
                    onChanged: (v) => setState(() => _selectedStatus = v!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _categoryController,
              decoration: const InputDecoration(labelText: 'Category ID', border: OutlineInputBorder()),
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descController,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder()),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton(
                onPressed: _submit,
                child: const Text('Save Product'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}