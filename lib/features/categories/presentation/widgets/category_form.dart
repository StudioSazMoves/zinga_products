import 'package:flutter/material.dart';
import '../../domain/models/category_model.dart';
import '../../domain/models/category_status.dart';
import '../../domain/models/category_type.dart';

class CategoryForm extends StatefulWidget {
  final CategoryModel? initialCategory;
  final Function(CategoryModel) onSubmit;

  const CategoryForm({
    super.key,
    this.initialCategory,
    required this.onSubmit,
  });

  @override
  State<CategoryForm> createState() => _CategoryFormState();
}

class _CategoryFormState extends State<CategoryForm> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _codeController;
  late TextEditingController _nameEnController;
  late TextEditingController _nameSiController;
  late TextEditingController _nameTaController;
  late TextEditingController _descController;
  late TextEditingController _seoTitleController;
  late TextEditingController _seoDescController;

  late CategoryStatus _selectedStatus;
  late CategoryType _selectedType;
  bool _isFeatured = false;
  bool _isVisibleOnWebsite = true;
  bool _isVisibleOnPos = true;
  bool _isVisibleOnMobileApp = true;

  @override
  void initState() {
    super.initState();
    final cat = widget.initialCategory;
    _codeController = TextEditingController(text: cat?.categoryCode ?? '');
    _nameEnController = TextEditingController(text: cat?.categoryNameEnglish ?? '');
    _nameSiController = TextEditingController(text: cat?.categoryNameSinhala ?? '');
    _nameTaController = TextEditingController(text: cat?.categoryNameTamil ?? '');
    _descController = TextEditingController(text: cat?.description ?? '');
    _seoTitleController = TextEditingController(text: cat?.seoTitle ?? '');
    _seoDescController = TextEditingController(text: cat?.seoDescription ?? '');

    _selectedStatus = cat?.status ?? CategoryStatus.active;
    _selectedType = cat?.categoryType ?? CategoryType.mainCategory;
    _isFeatured = cat?.isFeatured ?? false;
    _isVisibleOnWebsite = cat?.isVisibleOnWebsite ?? true;
    _isVisibleOnPos = cat?.isVisibleOnPos ?? true;
    _isVisibleOnMobileApp = cat?.isVisibleOnMobileApp ?? true;
  }

  @override
  void dispose() {
    _codeController.dispose();
    _nameEnController.dispose();
    _nameSiController.dispose();
    _nameTaController.dispose();
    _descController.dispose();
    _seoTitleController.dispose();
    _seoDescController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      final cat = CategoryModel(
        categoryId: widget.initialCategory?.categoryId ?? DateTime.now().millisecondsSinceEpoch.toString(),
        categoryCode: _codeController.text.trim(),
        categoryNameEnglish: _nameEnController.text.trim(),
        categoryNameSinhala: _nameSiController.text.trim(),
        categoryNameTamil: _nameTaController.text.trim(),
        description: _descController.text.trim(),
        status: _selectedStatus,
        categoryType: _selectedType,
        isFeatured: _isFeatured,
        isVisibleOnWebsite: _isVisibleOnWebsite,
        isVisibleOnPos: _isVisibleOnPos,
        isVisibleOnMobileApp: _isVisibleOnMobileApp,
        seoTitle: _seoTitleController.text.trim(),
        seoDescription: _seoDescController.text.trim(),
        createdBy: widget.initialCategory?.createdBy ?? 'ADMIN',
        updatedBy: 'ADMIN',
        createdDate: widget.initialCategory?.createdDate ?? DateTime.now(),
        updatedDate: DateTime.now(),
      );
      widget.onSubmit(cat);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.initialCategory == null ? 'Create New Category' : 'Edit Category',
              style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _codeController,
                    decoration: const InputDecoration(labelText: 'Category Code *', border: OutlineInputBorder()),
                    validator: (v) => v == null || v.isEmpty ? 'Code is required' : null,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 3,
                  child: DropdownButtonFormField<CategoryStatus>(
                    initialValue: _selectedStatus, // Updated from value to initialValue
                    decoration: const InputDecoration(labelText: 'Status', border: OutlineInputBorder()),
                    items: CategoryStatus.values.map((s) => DropdownMenuItem(value: s, child: Text(s.displayName))).toList(),
                    onChanged: (val) => setState(() => _selectedStatus = val ?? CategoryStatus.active),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<CategoryType>(
                    initialValue: _selectedType, // Updated from value to initialValue
                    decoration: const InputDecoration(labelText: 'Category Type', border: OutlineInputBorder()),
                    items: CategoryType.values.map((t) => DropdownMenuItem(value: t, child: Text(t.displayName))).toList(),
                    onChanged: (val) => setState(() => _selectedType = val ?? CategoryType.mainCategory),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameEnController,
              decoration: const InputDecoration(labelText: 'Category Name (English) *', border: OutlineInputBorder()),
              validator: (v) => v == null || v.isEmpty ? 'English Name is required' : null,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _nameSiController,
                    decoration: const InputDecoration(labelText: 'Category Name (Sinhala)', border: OutlineInputBorder()),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _nameTaController,
                    decoration: const InputDecoration(labelText: 'Category Name (Tamil)', border: OutlineInputBorder()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descController,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 24),
            Text('Channel Visibility & Flags', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                FilterChip(
                  label: const Text('Featured'),
                  selected: _isFeatured,
                  onSelected: (val) => setState(() => _isFeatured = val),
                ),
                FilterChip(
                  label: const Text('Website'),
                  selected: _isVisibleOnWebsite,
                  onSelected: (val) => setState(() => _isVisibleOnWebsite = val),
                ),
                FilterChip(
                  label: const Text('POS System'),
                  selected: _isVisibleOnPos,
                  onSelected: (val) => setState(() => _isVisibleOnPos = val),
                ),
                FilterChip(
                  label: const Text('Mobile App'),
                  selected: _isVisibleOnMobileApp,
                  onSelected: (val) => setState(() => _isVisibleOnMobileApp = val),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text('SEO Optimization', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextFormField(
              controller: _seoTitleController,
              decoration: const InputDecoration(labelText: 'SEO Title', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _seoDescController,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'SEO Description', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton(
                onPressed: _submit,
                child: const Text('Save Category'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}