import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/category_model.dart';
import '../providers/category_list_provider.dart';
import '../providers/category_search_provider.dart';
import '../providers/category_provider.dart';
import '../widgets/category_table.dart';
import '../widgets/category_card.dart';
import '../widgets/category_form.dart';
import '../widgets/category_details_dialog.dart';

class CategoryScreen extends ConsumerStatefulWidget {
  const CategoryScreen({super.key});

  @override
  ConsumerState<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends ConsumerState<CategoryScreen> {
  bool _isTableView = true;

  void _openForm([CategoryModel? category]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: FractionallySizedBox(
          heightFactor: 0.85,
          child: CategoryForm(
            initialCategory: category,
            onSubmit: (cat) {
              Navigator.pop(context);
              if (category == null) {
                ref.read(categoryProvider.notifier).createCategory(cat);
              } else {
                ref.read(categoryProvider.notifier).updateCategory(cat);
              }
              ref.read(categoryListProvider.notifier).refresh();
            },
          ),
        ),
      ),
    );
  }

  void _showDetails(CategoryModel category) {
    showDialog(
      context: context,
      builder: (context) => CategoryDetailsDialog(
        category: category,
        onEdit: () {
          Navigator.pop(context);
          _openForm(category);
        },
        onArchive: () {
          Navigator.pop(context);
          // Archive action hook
        },
        onDuplicate: () {
          Navigator.pop(context);
          final duplicated = category.copyWith(
            categoryId: DateTime.now().millisecondsSinceEpoch.toString(),
            categoryCode: '${category.categoryCode}_COPY',
            categoryNameEnglish: '${category.categoryNameEnglish} (Copy)',
          );
          ref.read(categoryProvider.notifier).createCategory(duplicated);
          ref.read(categoryListProvider.notifier).refresh();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categoryListAsync = ref.watch(categoryListProvider);
    final selectedIds = ref.watch(categorySelectionProvider);
    final searchQuery = ref.watch(categorySearchProvider);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        // මෙන්න ලෝගෝ එකයි නමයි තියෙන තැන (.png)
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8.0),
              child: Image.asset(
                'assets/images/logo.png', // මෙතන PNG කරලා තියෙන්නේ
                height: 36,
                width: 36,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            const Text('Category Management (ERP)'),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(_isTableView ? Icons.grid_view : Icons.table_chart),
            tooltip: 'Toggle View',
            onPressed: () => setState(() => _isTableView = !_isTableView),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: () => ref.read(categoryListProvider.notifier).refresh(),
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
                      hintText: 'Search categories by name or code...',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (val) => ref.read(categorySearchProvider.notifier).updateQuery(val),
                  ),
                ),
                const SizedBox(width: 16),
                FilledButton.icon(
                  onPressed: () => _openForm(),
                  icon: const Icon(Icons.add),
                  label: const Text('New Category'),
                ),
              ],
            ),
          ),
          Expanded(
            child: categoryListAsync.when(
              data: (categories) {
                final filtered = categories.where((c) {
                  if (searchQuery.isEmpty) return true;
                  return c.categoryNameEnglish.toLowerCase().contains(searchQuery.toLowerCase()) ||
                      c.categoryCode.toLowerCase().contains(searchQuery.toLowerCase());
                }).toList();

                if (filtered.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.inbox, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text('No categories found', style: TextStyle(fontSize: 18, color: Colors.grey)),
                      ],
                    ),
                  );
                }

                if (_isTableView) {
                  return LayoutBuilder(
                    builder: (context, constraints) => CategoryTable(
                      categories: filtered,
                      selectedIds: selectedIds,
                      onSelectToggle: (id) => ref.read(categorySelectionProvider.notifier).toggleSelection(id),
                      onViewDetails: _showDetails,
                      onEdit: _openForm,
                      onDelete: (id) => ref.read(categoryProvider.notifier).deleteCategory(id),
                    ),
                  );
                } else {
                  return GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 300,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 1.3,
                    ),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final category = filtered[index];
                      return CategoryCard(
                        category: category,
                        onTap: () => _showDetails(category),
                        onEdit: () => _openForm(category),
                        onDelete: () => ref.read(categoryProvider.notifier).deleteCategory(category.categoryId),
                        onDuplicate: () {
                          final duplicated = category.copyWith(
                            categoryId: DateTime.now().millisecondsSinceEpoch.toString(),
                            categoryCode: '${category.categoryCode}_COPY',
                            categoryNameEnglish: '${category.categoryNameEnglish} (Copy)',
                          );
                          ref.read(categoryProvider.notifier).createCategory(duplicated);
                        },
                      );
                    },
                  );
                }
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(
                child: Text('Error loading categories: $err', style: TextStyle(color: theme.colorScheme.error)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}