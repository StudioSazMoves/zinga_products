// category_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/category_model.dart';
import '../../domain/models/category_status.dart';

/// Enterprise Notifier for Category CRUD and Bulk Operations.
class CategoryNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {
    // Initial state is idle
  }

  Future<void> createCategory(CategoryModel category) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      // TODO: Call Repository / Firestore service implementation
    });
  }

  Future<void> updateCategory(CategoryModel category) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      // TODO: Call Repository / Firestore service implementation
    });
  }

  Future<void> deleteCategory(String categoryId) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      // TODO: Call Repository / Firestore service implementation
    });
  }

  Future<void> bulkDelete(List<String> categoryIds) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      // TODO: Bulk delete implementation
    });
  }

  Future<void> bulkUpdateStatus(List<String> categoryIds, CategoryStatus status) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      // TODO: Bulk status update implementation
    });
  }
}

final categoryProvider = AsyncNotifierProvider<CategoryNotifier, void>(CategoryNotifier.new);

/// State management for selecting categories during bulk operations.
class CategorySelectionNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => {};

  void toggleSelection(String categoryId) {
    if (state.contains(categoryId)) {
      state = {...state}.where((id) => id != categoryId).toSet();
    } else {
      state = {...state, categoryId};
    }
  }

  void selectAll(List<String> categoryIds) {
    state = {...categoryIds};
  }

  void clearSelection() {
    state = {};
  }
}

final categorySelectionProvider = NotifierProvider<CategorySelectionNotifier, Set<String>>(CategorySelectionNotifier.new);