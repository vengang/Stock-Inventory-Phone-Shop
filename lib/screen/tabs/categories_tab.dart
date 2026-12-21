// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phone_shop/controller/auth_controller.dart';
import 'package:phone_shop/controller/category_controller.dart';
import 'package:phone_shop/core/theme/app_theme.dart';
import 'package:phone_shop/model/category_model.dart';
import 'package:phone_shop/routes/app_routes.dart';
import 'package:phone_shop/widget/empty_state_view.dart';

class CategoriesTab extends StatelessWidget {
  const CategoriesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final categoryController = Get.find<CategoryController>();
    final authController = Get.find<AuthController>();

    return Obx(() {
      if (categoryController.isLoading.value &&
          categoryController.categories.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      if (categoryController.errorMessage.value != null &&
          categoryController.categories.isEmpty) {
        return EmptyStateView(
          icon: Icons.cloud_off_rounded,
          title: 'Unable to Load Categories',
          subtitle: categoryController.errorMessage.value!,
          actionLabel: 'Retry',
          onAction: () => categoryController.fetchCategories(refresh: true),
        );
      }

      final items = categoryController.categories;
      if (items.isEmpty) {
        return EmptyStateView(
          icon: Icons.category_outlined,
          title: 'No Categories Yet',
          subtitle: 'Categories help organize your phone shop inventory.',
          actionLabel: 'Refresh',
          onAction: () => categoryController.fetchCategories(refresh: true),
        );
      }

      final isAdmin = authController.isAdmin;

      return RefreshIndicator(
        onRefresh: () => categoryController.fetchCategories(refresh: true),
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
          itemCount: items.length + (categoryController.hasMore ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == items.length) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Center(
                  child: Obx(
                    () => categoryController.isLoadingMore.value
                        ? const CircularProgressIndicator()
                        : OutlinedButton(
                            onPressed: categoryController.loadMoreCategories,
                            child: const Text('Load More Categories'),
                          ),
                  ),
                ),
              );
            }

            final category = items[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppTheme.secondary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.category_rounded,
                    color: AppTheme.secondary,
                  ),
                ),
                title: Text(
                  category.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (category.description != null &&
                        category.description!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        category.description!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${category.productsCount} products',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                trailing: isAdmin
                    ? PopupMenuButton<String>(
                        onSelected: (action) {
                          if (action == 'edit') {
                            Get.toNamed(
                              AppRoutes.categoryForm,
                              arguments: category,
                            );
                          } else if (action == 'delete') {
                            _confirmDelete(
                              context,
                              categoryController,
                              category,
                            );
                          }
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [
                                Icon(Icons.edit_outlined, size: 18),
                                SizedBox(width: 8),
                                Text('Edit'),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.delete_outline_rounded,
                                  size: 18,
                                  color: AppTheme.danger,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Delete',
                                  style: TextStyle(color: AppTheme.danger),
                                ),
                              ],
                            ),
                          ),
                        ],
                      )
                    : null,
              ),
            );
          },
        ),
      );
    });
  }

  void _confirmDelete(
    BuildContext context,
    CategoryController controller,
    CategoryModel category,
  ) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Category'),
        content: Text(
          'Delete "${category.name}"? Categories with existing products cannot be deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.danger),
            onPressed: () {
              Navigator.of(dialogContext).pop();
              controller.deleteCategory(category.id);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
