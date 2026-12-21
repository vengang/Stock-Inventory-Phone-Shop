// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phone_shop/controller/auth_controller.dart';
import 'package:phone_shop/controller/product_controller.dart';
import 'package:phone_shop/core/theme/app_theme.dart';
import 'package:phone_shop/core/utils/formatters.dart';
import 'package:phone_shop/model/product_model.dart';
import 'package:phone_shop/routes/app_routes.dart';
import 'package:phone_shop/widget/product_image.dart';
import 'package:phone_shop/widget/stock_badge.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late ProductModel _product;
  bool _refreshing = false;

  @override
  void initState() {
    super.initState();
    _product = Get.arguments as ProductModel;
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() => _refreshing = true);
    final fresh =
        await Get.find<ProductController>().getProductDetail(_product.id);
    if (mounted) {
      setState(() {
        if (fresh != null) _product = fresh;
        _refreshing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    final productController = Get.find<ProductController>();

    return Obx(() {
      final liveProduct = productController.products.firstWhereOrNull(
            (p) => p.id == _product.id,
          ) ??
          _product;
      final isAdmin = authController.isAdmin;

      return Scaffold(
        appBar: AppBar(
          title: const Text('Product Details'),
          actions: [
            if (isAdmin)
              IconButton(
                tooltip: 'Edit Product',
                onPressed: () async {
                  final updated = await Get.toNamed(
                    AppRoutes.productForm,
                    arguments: liveProduct,
                  );
                  if (updated == true) {
                    _refresh();
                  }
                },
                icon: const Icon(Icons.edit_outlined),
              ),
            if (isAdmin)
              IconButton(
                tooltip: 'Delete Product',
                onPressed: () =>
                    _confirmDelete(context, productController, liveProduct),
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppTheme.danger,
                ),
              ),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (_refreshing)
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: LinearProgressIndicator(minHeight: 2),
                ),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (ProductImage.isValidHttpUrl(liveProduct.imgUrl)) ...[
                        ProductImage(
                          imgUrl: liveProduct.imgUrl,
                          width: double.infinity,
                          height: 200,
                          borderRadius: 14,
                          iconSize: 48,
                          fit: BoxFit.contain,
                          backgroundColor: const Color(0xFFF8FAFC),
                        ),
                        const SizedBox(height: 16),
                      ],
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (!ProductImage.isValidHttpUrl(
                            liveProduct.imgUrl,
                          )) ...[
                            const ProductImage(
                              imgUrl: null,
                              width: 56,
                              height: 56,
                              borderRadius: 14,
                              iconSize: 30,
                            ),
                            const SizedBox(width: 14),
                          ],
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  liveProduct.name,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${liveProduct.brand} • ${liveProduct.model}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Text(
                            AppFormatters.currency(liveProduct.price),
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.primary,
                            ),
                          ),
                          const Spacer(),
                          StockBadge(quantity: liveProduct.quantity),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Specifications & Info',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _InfoRow(label: 'SKU', value: liveProduct.sku),
                      _InfoRow(
                        label: 'Category',
                        value: liveProduct.category?.name ??
                            'Category #${liveProduct.categoryId}',
                      ),
                      _InfoRow(label: 'Brand', value: liveProduct.brand),
                      _InfoRow(label: 'Model', value: liveProduct.model),
                      _InfoRow(
                        label: 'Quantity',
                        value: '${liveProduct.quantity} units',
                      ),
                      _InfoRow(
                        label: 'Updated',
                        value: AppFormatters.dateTime(liveProduct.updatedAt),
                      ),
                      if (liveProduct.description != null &&
                          liveProduct.description!.isNotEmpty) ...[
                        const Divider(height: 24),
                        const Text(
                          'Description',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          liveProduct.description!,
                          style: const TextStyle(
                            fontSize: 14,
                            height: 1.45,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.success,
                        minimumSize: const Size.fromHeight(48),
                      ),
                      onPressed: () async {
                        final changed = await Get.toNamed(
                          AppRoutes.stockTransactionForm,
                          arguments: {
                            'product': liveProduct,
                            'type': 'IN',
                          },
                        );
                        if (changed == true) _refresh();
                      },
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Stock IN'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.danger,
                        minimumSize: const Size.fromHeight(48),
                      ),
                      onPressed: liveProduct.quantity > 0
                          ? () async {
                              final changed = await Get.toNamed(
                                AppRoutes.stockTransactionForm,
                                arguments: {
                                  'product': liveProduct,
                                  'type': 'OUT',
                                },
                              );
                              if (changed == true) _refresh();
                            }
                          : null,
                      icon: const Icon(Icons.remove_rounded),
                      label: const Text('Stock OUT'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    });
  }

  void _confirmDelete(
    BuildContext context,
    ProductController controller,
    ProductModel product,
  ) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Product'),
        content: Text(
          'Delete "${product.name}"? Products with stock transaction history cannot be deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.danger),
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              final deleted = await controller.deleteProduct(product.id);
              if (deleted && context.mounted) {
                Navigator.of(context).pop();
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
