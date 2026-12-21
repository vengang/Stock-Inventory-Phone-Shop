// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phone_shop/controller/product_controller.dart';
import 'package:phone_shop/core/theme/app_theme.dart';
import 'package:phone_shop/core/utils/formatters.dart';
import 'package:phone_shop/model/product_model.dart';
import 'package:phone_shop/routes/app_routes.dart';
import 'package:phone_shop/widget/empty_state_view.dart';
import 'package:phone_shop/widget/product_image.dart';
import 'package:phone_shop/widget/stock_badge.dart';

class LowStockAlertsScreen extends StatelessWidget {
  const LowStockAlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final productController = Get.find<ProductController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Low Stock Alerts'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: productController.fetchLowStockProducts,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Obx(() {
        if (productController.isLoadingLowStock.value &&
            productController.lowStockProducts.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (productController.lowStockError.value != null &&
            productController.lowStockProducts.isEmpty) {
          return EmptyStateView(
            icon: Icons.cloud_off_rounded,
            title: 'Unable to Load Alerts',
            subtitle: productController.lowStockError.value!,
            actionLabel: 'Retry',
            onAction: productController.fetchLowStockProducts,
          );
        }

        final items = productController.lowStockProducts;
        final outOfStock = items.where((p) => p.isOutOfStock).toList();
        final lowStock = items.where((p) => p.isLowStock).toList();

        if (items.isEmpty) {
          return EmptyStateView(
            icon: Icons.check_circle_outline_rounded,
            title: 'All Stock Levels Healthy',
            subtitle:
                'No products are out of stock or at or below ${ProductController.lowStockThreshold} units.',
            actionLabel: 'Refresh',
            onAction: productController.fetchLowStockProducts,
          );
        }

        return RefreshIndicator(
          onRefresh: productController.fetchLowStockProducts,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: _AlertSummaryCard(
                      label: 'Out of Stock',
                      count: outOfStock.length,
                      color: AppTheme.danger,
                      icon: Icons.error_outline_rounded,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _AlertSummaryCard(
                      label: 'Low (≤ ${ProductController.lowStockThreshold})',
                      count: lowStock.length,
                      color: AppTheme.warning,
                      icon: Icons.warning_amber_rounded,
                    ),
                  ),
                ],
              ),
              if (outOfStock.isNotEmpty) ...[
                const SizedBox(height: 18),
                const _SectionHeader(
                  title: 'Out of Stock',
                  color: AppTheme.danger,
                ),
                const SizedBox(height: 8),
                ...outOfStock.map(
                  (product) => _AlertProductCard(
                    product: product,
                    onRestock: () => _openRestock(product, productController),
                  ),
                ),
              ],
              if (lowStock.isNotEmpty) ...[
                const SizedBox(height: 18),
                const _SectionHeader(
                  title: 'Low Stock',
                  color: AppTheme.warning,
                ),
                const SizedBox(height: 8),
                ...lowStock.map(
                  (product) => _AlertProductCard(
                    product: product,
                    onRestock: () => _openRestock(product, productController),
                  ),
                ),
              ],
            ],
          ),
        );
      }),
    );
  }

  Future<void> _openRestock(
    ProductModel product,
    ProductController productController,
  ) async {
    final changed = await Get.toNamed(
      AppRoutes.stockTransactionForm,
      arguments: {
        'product': product,
        'type': 'IN',
      },
    );
    if (changed == true) {
      await productController.fetchLowStockProducts();
    }
  }
}

class _AlertSummaryCard extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  final IconData icon;

  const _AlertSummaryCard({
    required this.label,
    required this.count,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                count.toString(),
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final Color color;

  const _SectionHeader({required this.title, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _AlertProductCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback onRestock;

  const _AlertProductCard({
    required this.product,
    required this.onRestock,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = product.isOutOfStock
        ? AppTheme.danger.withValues(alpha: 0.35)
        : AppTheme.warning.withValues(alpha: 0.35);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: borderColor),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => Get.toNamed(AppRoutes.productDetail, arguments: product),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ProductImage(
                imgUrl: product.imgUrl,
                width: 48,
                height: 48,
                borderRadius: 10,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${product.sku} • ${AppFormatters.currency(product.price)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    StockBadge(quantity: product.quantity),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.success,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                ),
                onPressed: onRestock,
                icon: const Icon(Icons.add_rounded, size: 16),
                label: const Text('Restock'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
