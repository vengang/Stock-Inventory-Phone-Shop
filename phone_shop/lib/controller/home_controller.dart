import 'package:get/get.dart';
import 'package:phone_shop/controller/auth_controller.dart';
import 'package:phone_shop/controller/category_controller.dart';
import 'package:phone_shop/controller/product_controller.dart';
import 'package:phone_shop/controller/stock_transaction_controller.dart';

class HomeController extends GetxController {
  final RxInt currentIndex = 0.obs;

  void changeTab(int index) {
    currentIndex.value = index;
  }

  Future<void> refreshAll() async {
    await Future.wait([
      Get.find<AuthController>().refreshProfile(),
      Get.find<ProductController>().fetchProducts(refresh: true),
      Get.find<CategoryController>().fetchCategories(refresh: true),
      Get.find<CategoryController>().fetchAllCategories(),
      Get.find<StockTransactionController>().fetchTransactions(refresh: true),
    ]);
  }
}
