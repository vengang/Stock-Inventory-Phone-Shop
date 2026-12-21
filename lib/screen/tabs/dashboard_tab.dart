// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phone_shop/controller/auth_controller.dart';
import 'package:phone_shop/controller/category_controller.dart';
import 'package:phone_shop/controller/home_controller.dart';
import 'package:phone_shop/controller/product_controller.dart';
import 'package:phone_shop/controller/stock_transaction_controller.dart';
import 'package:phone_shop/core/theme/app_theme.dart';
import 'package:phone_shop/core/utils/formatters.dart';
import 'package:phone_shop/routes/app_routes.dart';
import 'package:phone_shop/widget/role_badge.dart';

class DashboardTab extends StatelessWidget {
  const DashboardTab({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    final homeController = Get.find<HomeController>();
    final productController = Get.find<ProductController>();
    final categoryController = Get.find<CategoryController>();
    final stockController = Get.find<StockTransactionController>();

    return RefreshIndicator(
      onRefresh: homeController.refreshAll,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Obx(() {
            final user = authController.currentUser.value;
            return Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.primary, Color(0xFF2563EB)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome back,',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user?.name ?? 'Team Member',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user?.email ?? '',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (user != null)
                    Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: RoleBadge(role: user.role),
                    ),
                ],
              ),
            );
          }),
          const SizedBox(height: 18),
          Obx(() {
            final lowCount = productController.lowStockCount;
            final outCount = productController.outOfStockCount;
            final totalAlerts = lowCount + outCount;
            if (totalAlerts == 0) return const SizedBox.shrink();

            final alertColor = outCount > 0 ? AppTheme.danger : AppTheme.warning;
            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: alertColor.withValues(alpha: 0.09),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: alertColor.withValues(alpha: 0.35)),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: alertColor, size: 26),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Low Stock Alert ($totalAlerts)',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: alertColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$outCount out of stock • $lowCount low stock (≤ ${ProductController.lowStockThreshold})',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => Get.toNamed(AppRoutes.lowStockAlerts),
                    child: const Text('View'),
                  ),
                ],
              ),
            );
          }),
          Obx(() {
            final lowOrOut = productController.alertCount;
            return GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.45,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _StatCard(
                  title: 'Products',
                  value: productController.total.value.toString(),
                  icon: Icons.smartphone_rounded,
                  color: AppTheme.primary,
                  onTap: () => homeController.changeTab(1),
                ),
                _StatCard(
                  title: 'Categories',
                  value: categoryController.total.value.toString(),
                  icon: Icons.category_rounded,
                  color: AppTheme.secondary,
                  onTap: () => homeController.changeTab(2),
                ),
                _StatCard(
                  title: 'Low / Out Stock',
                  value: lowOrOut.toString(),
                  icon: Icons.warning_amber_rounded,
                  color: lowOrOut > 0 ? AppTheme.warning : AppTheme.success,
                  onTap: () => Get.toNamed(AppRoutes.lowStockAlerts),
                ),
                _StatCard(
                  title: 'Stock Logs',
                  value: stockController.total.value.toString(),
                  icon: Icons.swap_vert_circle_rounded,
                  color: const Color(0xFF7C3AED),
                  onTap: () => homeController.changeTab(3),
                ),
              ],
            );
          }),
          const SizedBox(height: 20),
          const Text(
            'Quick Actions',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Obx(() {
            final isAdmin = authController.isAdmin;
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _QuickActionChip(
                  icon: Icons.add_circle_outline_rounded,
                  label: 'Stock IN',
                  color: AppTheme.success,
                  onTap: () => Get.toNamed(
                    AppRoutes.stockTransactionForm,
                    arguments: {'type': 'IN'},
                  ),
                ),
                _QuickActionChip(
                  icon: Icons.remove_circle_outline_rounded,
                  label: 'Stock OUT',
                  color: AppTheme.danger,
                  onTap: () => Get.toNamed(
                    AppRoutes.stockTransactionForm,
                    arguments: {'type': 'OUT'},
                  ),
                ),
                if (isAdmin)
                  _QuickActionChip(
                    icon: Icons.add_box_outlined,
                    label: 'New Product',
                    color: AppTheme.primary,
                    onTap: () => Get.toNamed(AppRoutes.productForm),
                  ),
                if (isAdmin)
                  _QuickActionChip(
                    icon: Icons.create_new_folder_outlined,
                    label: 'New Category',
                    color: AppTheme.secondary,
                    onTap: () => Get.toNamed(AppRoutes.categoryForm),
                  ),
                _QuickActionChip(
                  icon: Icons.warning_amber_rounded,
                  label: 'Low Stock Alerts',
                  color: AppTheme.warning,
                  onTap: () => Get.toNamed(AppRoutes.lowStockAlerts),
                ),
                _QuickActionChip(
                  icon: Icons.assessment_outlined,
                  label: 'Reports',
                  color: const Color(0xFF7C3AED),
                  onTap: () => homeController.changeTab(4),
                ),
              ],
            );
          }),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Stock Activity',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              TextButton(
                onPressed: () => homeController.changeTab(3),
                child: const Text('View all'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Obx(() {
            if (stockController.isLoading.value &&
                stockController.transactions.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 28),
                child: Center(child: CircularProgressIndicator()),
              );
            }

            final recent = stockController.transactions.take(5).toList();
            if (recent.isEmpty) {
              return const Card(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(
                    child: Text(
                      'No stock transactions recorded yet.',
                      style: TextStyle(color: AppTheme.textSecondary),
                    ),
                  ),
                ),
              );
            }

            return Column(
              children: recent.map((tx) {
                final isIn = tx.isStockIn;
                final color = isIn ? AppTheme.success : AppTheme.danger;
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: color.withValues(alpha: 0.12),
                      child: Icon(
                        isIn
                            ? Icons.arrow_downward_rounded
                            : Icons.arrow_upward_rounded,
                        color: color,
                      ),
                    ),
                    title: Text(
                      tx.product?.name ?? 'Product #${tx.productId}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '${tx.creator?.name ?? 'Staff'} • ${AppFormatters.dateTime(tx.createdAt)}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: Text(
                      '${isIn ? '+' : '-'}${tx.quantity}',
                      style: TextStyle(
                        color: color,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                );
              }).toList(),
            );
          }),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(icon, color: color, size: 18),
      label: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
      backgroundColor: color.withValues(alpha: 0.08),
      side: BorderSide(color: color.withValues(alpha: 0.25)),
      onPressed: onTap,
    );
  }
}
