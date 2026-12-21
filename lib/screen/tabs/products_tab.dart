// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phone_shop/controller/category_controller.dart';
import 'package:phone_shop/controller/product_controller.dart';
import 'package:phone_shop/core/theme/app_theme.dart';
import 'package:phone_shop/core/utils/formatters.dart';
import 'package:phone_shop/routes/app_routes.dart';
import 'package:phone_shop/widget/empty_state_view.dart';
import 'package:phone_shop/widget/product_image.dart';
import 'package:phone_shop/widget/stock_badge.dart';

class ProductsTab extends StatefulWidget {
  const ProductsTab({super.key});

  @override
  State<ProductsTab> createState() => _ProductsTabState();
}

class _ProductsTabState extends State<ProductsTab> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productController = Get.find<ProductController>();
    final categoryController = Get.find<CategoryController>();

    return Column(
      children: [
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            children: [
              TextField(
                controller: _searchController,
                onChanged: (value) =>
                    productController.searchQuery.value = value,
                decoration: InputDecoration(
                  hintText: 'Search by name, brand, model, or SKU...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: Obx(() {
                    if (productController.searchQuery.value.isEmpty) {
                      return const SizedBox.shrink();
                    }
                    return IconButton(
                      onPressed: () {
                        _searchController.clear();
                        productController.searchQuery.value = '';
                      },
                      icon: const Icon(Icons.close_rounded),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 10),
              Obx(() {
                final stockFilter = productController.stockFilter.value;
                final lowCount = productController.lowStockCount;
                final outCount = productController.outOfStockCount;
                return SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: const Text('All Stock'),
                          selected: stockFilter == 'ALL',
                          onSelected: (_) =>
                              productController.stockFilter.value = 'ALL',
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text('Low Stock ($lowCount)'),
                          selected: stockFilter == 'LOW',
                          selectedColor:
                              AppTheme.warning.withValues(alpha: 0.2),
                          onSelected: (_) {
                            productController.stockFilter.value =
                                stockFilter == 'LOW' ? 'ALL' : 'LOW';
                          },
                        ),
                      ),
                      ChoiceChip(
                        label: Text('Out of Stock ($outCount)'),
                        selected: stockFilter == 'OUT',
                        selectedColor: AppTheme.danger.withValues(alpha: 0.2),
                        onSelected: (_) {
                          productController.stockFilter.value =
                              stockFilter == 'OUT' ? 'ALL' : 'OUT';
                        },
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 8),
              Obx(() {
                final categories = categoryController.allCategories;
                final selectedId = productController.selectedCategoryId.value;
                return SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: const Text('All'),
                          selected: selectedId == null,
                          onSelected: (_) => productController
                              .selectedCategoryId.value = null,
                        ),
                      ),
                      ...categories.map(
                        (cat) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(cat.name),
                            selected: selectedId == cat.id,
                            onSelected: (_) {
                              productController.selectedCategoryId.value =
                                  selectedId == cat.id ? null : cat.id;
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: Obx(() {
            if (productController.isLoading.value &&
                productController.products.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            if (productController.errorMessage.value != null &&
                productController.products.isEmpty) {
              return EmptyStateView(
                icon: Icons.cloud_off_rounded,
                title: 'Unable to Load Products',
                subtitle: productController.errorMessage.value!,
                actionLabel: 'Retry',
                onAction: () => productController.fetchProducts(refresh: true),
              );
            }

            final items = productController.filteredProducts;
            if (items.isEmpty) {
              return EmptyStateView(
                icon: Icons.smartphone_outlined,
                title: 'No Products Found',
                subtitle: productController.products.isEmpty
                    ? 'No products have been added yet.'
                    : 'Try adjusting your search or category filter.',
                actionLabel: 'Refresh',
                onAction: () => productController.fetchProducts(refresh: true),
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                await Future.wait([
                  productController.fetchProducts(refresh: true),
                  productController.fetchLowStockProducts(),
                ]);
              },
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                itemCount: items.length +
                    (productController.stockFilter.value == 'ALL' &&
                            productController.hasMore
                        ? 1
                        : 0),
                itemBuilder: (context, index) {
                  if (index == items.length) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Center(
                        child: Obx(
                          () => productController.isLoadingMore.value
                              ? const CircularProgressIndicator()
                              : OutlinedButton(
                                  onPressed:
                                      productController.loadMoreProducts,
                                  child: const Text('Load More Products'),
                                ),
                        ),
                      ),
                    );
                  }

                  final product = items[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => Get.toNamed(
                        AppRoutes.productDetail,
                        arguments: product,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ProductImage(
                                  imgUrl: product.imgUrl,
                                  width: 52,
                                  height: 52,
                                  borderRadius: 12,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        product.name,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: AppTheme.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${product.brand} • ${product.model}',
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: AppTheme.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  AppFormatters.currency(product.price),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.primary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF1F5F9),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    'SKU: ${product.sku}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                ),
                                if (product.category != null) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppTheme.secondary
                                          .withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      product.category!.name,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: AppTheme.secondary,
                                      ),
                                    ),
                                  ),
                                ],
                                const Spacer(),
                                StockBadge(quantity: product.quantity),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          }),
        ),
      ],
    );
  }
}
