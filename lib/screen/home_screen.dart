// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phone_shop/controller/auth_controller.dart';
import 'package:phone_shop/controller/home_controller.dart';
import 'package:phone_shop/controller/product_controller.dart';
import 'package:phone_shop/core/theme/app_theme.dart';
import 'package:phone_shop/routes/app_routes.dart';
import 'package:phone_shop/screen/tabs/categories_tab.dart';
import 'package:phone_shop/screen/tabs/dashboard_tab.dart';
import 'package:phone_shop/screen/tabs/products_tab.dart';
import 'package:phone_shop/screen/tabs/reports_tab.dart';
import 'package:phone_shop/screen/tabs/stock_transactions_tab.dart';
import 'package:phone_shop/widget/role_badge.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const List<String> _titles = [
    'Dashboard',
    'Products',
    'Categories',
    'Stock History',
    'Reports',
  ];

  @override
  Widget build(BuildContext context) {
    final homeController = Get.find<HomeController>();
    final authController = Get.find<AuthController>();
    final productController = Get.find<ProductController>();

    return Obx(() {
      final index = homeController.currentIndex.value;
      final user = authController.currentUser.value;
      final alertCount = productController.alertCount;

      return Scaffold(
        appBar: AppBar(
          title: Text(
            _titles[index],
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          actions: [
            IconButton(
              tooltip: 'Low Stock Alerts',
              onPressed: () => Get.toNamed(AppRoutes.lowStockAlerts),
              icon: Badge(
                isLabelVisible: alertCount > 0,
                backgroundColor: AppTheme.danger,
                label: Text(
                  alertCount > 99 ? '99+' : alertCount.toString(),
                  style: const TextStyle(fontSize: 10),
                ),
                child: Icon(
                  alertCount > 0
                      ? Icons.notifications_active_outlined
                      : Icons.notifications_outlined,
                ),
              ),
            ),
            if (user != null)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: RoleBadge(role: user.role),
              ),
            IconButton(
              tooltip: 'Account',
              onPressed: () => _showAccountSheet(context, authController),
              icon: const Icon(Icons.account_circle_outlined),
            ),
            const SizedBox(width: 4),
          ],
        ),
        body: IndexedStack(
          index: index,
          children: const [
            DashboardTab(),
            ProductsTab(),
            CategoriesTab(),
            StockTransactionsTab(),
            ReportsTab(),
          ],
        ),
        floatingActionButton: _buildFab(index, authController),
        bottomNavigationBar: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: homeController.changeTab,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard_rounded),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(Icons.smartphone_outlined),
              selectedIcon: Icon(Icons.smartphone_rounded),
              label: 'Products',
            ),
            NavigationDestination(
              icon: Icon(Icons.category_outlined),
              selectedIcon: Icon(Icons.category_rounded),
              label: 'Categories',
            ),
            NavigationDestination(
              icon: Icon(Icons.swap_vert_circle_outlined),
              selectedIcon: Icon(Icons.swap_vert_circle_rounded),
              label: 'Stock',
            ),
            NavigationDestination(
              icon: Icon(Icons.assessment_outlined),
              selectedIcon: Icon(Icons.assessment_rounded),
              label: 'Reports',
            ),
          ],
        ),
      );
    });
  }

  Widget? _buildFab(int index, AuthController authController) {
    if (index == 1 && authController.isAdmin) {
      return FloatingActionButton(
        tooltip: 'Add Product',
        shape: const CircleBorder(),
        onPressed: () => Get.toNamed(AppRoutes.productForm),
        child: const Icon(Icons.add_rounded),
      );
    }
    if (index == 2 && authController.isAdmin) {
      return FloatingActionButton(
        tooltip: 'Add Category',
        shape: const CircleBorder(),
        onPressed: () => Get.toNamed(AppRoutes.categoryForm),
        child: const Icon(Icons.add_rounded),
      );
    }
    if (index == 3) {
      return FloatingActionButton(
        tooltip: 'Stock IN / OUT',
        shape: const CircleBorder(),
        onPressed: () => Get.toNamed(AppRoutes.stockTransactionForm),
        child: const Icon(Icons.swap_vert_rounded),
      );
    }
    return null;
  }

  void _showAccountSheet(
    BuildContext context,
    AuthController authController,
  ) {
    final user = authController.currentUser.value;
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: AppTheme.primary.withValues(alpha: 0.12),
                      child: Text(
                        (user?.name.isNotEmpty ?? false)
                            ? user!.name[0].toUpperCase()
                            : 'U',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.name ?? 'User',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            user?.email ?? '',
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (user != null) RoleBadge(role: user.role),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.verified_user_outlined),
                  title: const Text('Permissions'),
                  subtitle: Text(
                    authController.isAdmin
                        ? 'Full access: manage products, categories, and stock'
                        : 'Staff access: view products/categories and record stock IN/OUT',
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.tonalIcon(
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    _confirmLogout(context, authController);
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.danger.withValues(alpha: 0.1),
                    foregroundColor: AppTheme.danger,
                    minimumSize: const Size.fromHeight(48),
                  ),
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Sign Out'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _confirmLogout(BuildContext context, AuthController authController) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.danger),
            onPressed: () {
              Navigator.of(dialogContext).pop();
              authController.logout();
            },
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }
}
