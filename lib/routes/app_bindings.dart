import 'package:get/get.dart';
import 'package:phone_shop/controller/auth_controller.dart';
import 'package:phone_shop/controller/category_controller.dart';
import 'package:phone_shop/controller/home_controller.dart';
import 'package:phone_shop/controller/product_controller.dart';
import 'package:phone_shop/controller/report_controller.dart';
import 'package:phone_shop/controller/stock_transaction_controller.dart';
import 'package:phone_shop/core/network/api_client.dart';
import 'package:phone_shop/service/auth_service.dart';
import 'package:phone_shop/service/category_service.dart';
import 'package:phone_shop/service/product_service.dart';
import 'package:phone_shop/service/report_service.dart';
import 'package:phone_shop/service/stock_transaction_service.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<ApiClient>(
      ApiClient(
        onUnauthorized: () {
          if (Get.isRegistered<AuthController>()) {
            Get.find<AuthController>().handleUnauthorized();
          }
        },
      ),
      permanent: true,
    );
    Get.put<AuthService>(AuthService(Get.find<ApiClient>()), permanent: true);
    Get.put<AuthController>(
      AuthController(Get.find<AuthService>()),
      permanent: true,
    );
  }
}

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    final apiClient = Get.find<ApiClient>();

    Get.lazyPut<ProductService>(() => ProductService(apiClient));
    Get.lazyPut<CategoryService>(() => CategoryService(apiClient));
    Get.lazyPut<StockTransactionService>(
      () => StockTransactionService(apiClient),
    );
    Get.lazyPut<ReportService>(() => ReportService(apiClient));

    Get.put<HomeController>(HomeController());
    Get.put<CategoryController>(
      CategoryController(Get.find<CategoryService>()),
    );
    Get.put<ProductController>(
      ProductController(Get.find<ProductService>()),
    );
    Get.put<StockTransactionController>(
      StockTransactionController(
        Get.find<StockTransactionService>(),
        Get.find<ProductService>(),
      ),
    );
    Get.put<ReportController>(
      ReportController(Get.find<ReportService>()),
    );
  }
}
