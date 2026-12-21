import 'package:get/get.dart';
import 'package:phone_shop/controller/product_controller.dart';
import 'package:phone_shop/controller/report_controller.dart';
import 'package:phone_shop/core/network/api_exception.dart';
import 'package:phone_shop/core/utils/app_snackbar.dart';
import 'package:phone_shop/model/product_model.dart';
import 'package:phone_shop/model/stock_transaction_model.dart';
import 'package:phone_shop/service/product_service.dart';
import 'package:phone_shop/service/stock_transaction_service.dart';

class StockTransactionController extends GetxController {
  final StockTransactionService _transactionService;
  final ProductService _productService;

  StockTransactionController(
    this._transactionService,
    this._productService,
  );

  final RxList<StockTransactionModel> transactions =
      <StockTransactionModel>[].obs;
  final RxList<ProductModel> productOptions = <ProductModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool isLoadingOptions = false.obs;
  final RxBool isSubmitting = false.obs;
  final RxnString errorMessage = RxnString();
  final RxInt currentPage = 1.obs;
  final RxInt lastPage = 1.obs;
  final RxInt total = 0.obs;
  final RxString filterType = 'ALL'.obs;

  bool get hasMore => currentPage.value < lastPage.value;

  List<StockTransactionModel> get filteredTransactions {
    if (filterType.value == 'ALL') return transactions;
    return transactions
        .where((tx) => tx.type.toUpperCase() == filterType.value)
        .toList();
  }

  @override
  void onInit() {
    super.onInit();
    fetchTransactions(refresh: true);
  }

  Future<void> fetchTransactions({bool refresh = false}) async {
    if (refresh) {
      currentPage.value = 1;
    }
    isLoading.value = true;
    errorMessage.value = null;

    try {
      final result = await _transactionService.getTransactions(page: 1);
      transactions.assignAll(result.data);
      currentPage.value = result.currentPage;
      lastPage.value = result.lastPage;
      total.value = result.total;
    } on ApiException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Failed to load stock transactions.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadMoreTransactions() async {
    if (isLoadingMore.value || !hasMore) return;

    isLoadingMore.value = true;
    try {
      final nextPage = currentPage.value + 1;
      final result = await _transactionService.getTransactions(page: nextPage);
      transactions.addAll(result.data);
      currentPage.value = result.currentPage;
      lastPage.value = result.lastPage;
      total.value = result.total;
    } on ApiException catch (e) {
      AppSnackbar.error('Load More Failed', e.message);
    } finally {
      isLoadingMore.value = false;
    }
  }

  Future<void> loadProductOptions() async {
    isLoadingOptions.value = true;
    try {
      final all = await _productService.getAllProducts();
      productOptions.assignAll(all);
    } catch (_) {
      if (Get.isRegistered<ProductController>()) {
        productOptions.assignAll(Get.find<ProductController>().products);
      }
    } finally {
      isLoadingOptions.value = false;
    }
  }

  Future<StockTransactionModel?> getTransactionDetail(int id) async {
    try {
      return await _transactionService.getTransaction(id);
    } on ApiException catch (e) {
      AppSnackbar.error('Error', e.message);
      return null;
    }
  }

  Future<bool> createTransaction({
    required int productId,
    required String type,
    required int quantity,
    String? note,
  }) async {
    isSubmitting.value = true;
    try {
      await _transactionService.createTransaction(
        productId: productId,
        type: type,
        quantity: quantity,
        note: note,
      );

      if (Get.isRegistered<ProductController>()) {
        final productController = Get.find<ProductController>();
        productController.applyLocalStockDelta(productId, type, quantity);
        productController.fetchProducts(refresh: true);
        productController.fetchLowStockProducts();
      }
      if (Get.isRegistered<ReportController>()) {
        Get.find<ReportController>().fetchReport();
      }

      await fetchTransactions(refresh: true);
      AppSnackbar.success(
        'Stock Updated',
        'Stock $type transaction recorded successfully.',
      );
      return true;
    } on ApiException catch (e) {
      AppSnackbar.error('Transaction Failed', e.message);
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }
}
