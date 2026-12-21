import 'package:get/get.dart';
import 'package:phone_shop/routes/app_bindings.dart';
import 'package:phone_shop/routes/app_routes.dart';
import 'package:phone_shop/screen/category_form_screen.dart';
import 'package:phone_shop/screen/home_screen.dart';
import 'package:phone_shop/screen/login_screen.dart';
import 'package:phone_shop/screen/low_stock_alerts_screen.dart';
import 'package:phone_shop/screen/product_detail_screen.dart';
import 'package:phone_shop/screen/product_form_screen.dart';
import 'package:phone_shop/screen/splash_screen.dart';
import 'package:phone_shop/screen/stock_transaction_form_screen.dart';

class AppPages {
  static final List<GetPage<dynamic>> pages = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashScreen(),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginScreen(),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeScreen(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: AppRoutes.productDetail,
      page: () => const ProductDetailScreen(),
    ),
    GetPage(
      name: AppRoutes.productForm,
      page: () => const ProductFormScreen(),
    ),
    GetPage(
      name: AppRoutes.lowStockAlerts,
      page: () => const LowStockAlertsScreen(),
    ),
    GetPage(
      name: AppRoutes.categoryForm,
      page: () => const CategoryFormScreen(),
    ),
    GetPage(
      name: AppRoutes.stockTransactionForm,
      page: () => const StockTransactionFormScreen(),
    ),
  ];
}
