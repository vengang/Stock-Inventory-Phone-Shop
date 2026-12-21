import 'package:get/get.dart';
import 'package:phone_shop/controller/category_controller.dart';
import 'package:phone_shop/core/network/api_exception.dart';
import 'package:phone_shop/core/utils/app_snackbar.dart';
import 'package:phone_shop/model/product_model.dart';
import 'package:phone_shop/service/product_service.dart';

class ProductController extends GetxController {
  final ProductService _productService;

  ProductController(this._productService);

  static const int lowStockThreshold = 5;

  final RxList<ProductModel> products = <ProductModel>[].obs;
  final RxList<ProductModel> lowStockProducts = <ProductModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isLoadingLowStock = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool isSubmitting = false.obs;
  final RxnString errorMessage = RxnString();
  final RxnString lowStockError = RxnString();
  final RxInt currentPage = 1.obs;
  final RxInt lastPage = 1.obs;
  final RxInt total = 0.obs;
  final RxString searchQuery = ''.obs;
  final RxnInt selectedCategoryId = RxnInt();
  final RxString stockFilter = 'ALL'.obs; // ALL | LOW | OUT

  bool get hasMore => currentPage.value < lastPage.value;

  List<ProductModel> get filteredProducts {
    final query = searchQuery.value.trim().toLowerCase();
    final catId = selectedCategoryId.value;
    final currentStockFilter = stockFilter.value;

    final source = currentStockFilter == 'ALL' ? products : lowStockProducts;

    return source.where((product) {
      final matchesCategory = catId == null || product.categoryId == catId;
      if (!matchesCategory) return false;

      if (currentStockFilter == 'LOW' && !product.isLowStock) return false;
      if (currentStockFilter == 'OUT' && !product.isOutOfStock) return false;

      if (query.isEmpty) return true;

      return product.name.toLowerCase().contains(query) ||
          product.brand.toLowerCase().contains(query) ||
          product.model.toLowerCase().contains(query) ||
          product.sku.toLowerCase().contains(query);
    }).toList();
  }

  int get lowStockCount => lowStockProducts.isNotEmpty
      ? lowStockProducts.where((p) => p.isLowStock).length
      : products.where((p) => p.isLowStock).length;
  int get outOfStockCount => lowStockProducts.isNotEmpty
      ? lowStockProducts.where((p) => p.isOutOfStock).length
      : products.where((p) => p.isOutOfStock).length;
  int get alertCount => lowStockCount + outOfStockCount;

  @override
  void onInit() {
    super.onInit();
    fetchProducts(refresh: true);
    fetchLowStockProducts();
  }

  Future<void> fetchLowStockProducts() async {
    isLoadingLowStock.value = true;
    lowStockError.value = null;
    try {
      final items = await _productService.getLowStockProducts(
        threshold: lowStockThreshold,
      );
      lowStockProducts.assignAll(items);
    } on ApiException catch (e) {
      lowStockError.value = e.message;
    } catch (_) {
      lowStockError.value = 'Failed to load low-stock alerts.';
    } finally {
      isLoadingLowStock.value = false;
    }
  }

  Future<void> fetchProducts({bool refresh = false}) async {
    if (refresh) {
      currentPage.value = 1;
    }
    isLoading.value = true;
    errorMessage.value = null;

    try {
      final result = await _productService.getProducts(page: 1);
      products.assignAll(result.data);
      currentPage.value = result.currentPage;
      lastPage.value = result.lastPage;
      total.value = result.total;
    } on ApiException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Failed to load products.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadMoreProducts() async {
    if (isLoadingMore.value || !hasMore) return;

    isLoadingMore.value = true;
    try {
      final nextPage = currentPage.value + 1;
      final result = await _productService.getProducts(page: nextPage);
      products.addAll(result.data);
      currentPage.value = result.currentPage;
      lastPage.value = result.lastPage;
      total.value = result.total;
    } on ApiException catch (e) {
      AppSnackbar.error('Load More Failed', e.message);
    } finally {
      isLoadingMore.value = false;
    }
  }

  Future<ProductModel?> getProductDetail(int id) async {
    try {
      final product = await _productService.getProduct(id);
      final idx = products.indexWhere((p) => p.id == id);
      if (idx != -1) {
        products[idx] = product;
      }
      return product;
    } on ApiException catch (e) {
      AppSnackbar.error('Error', e.message);
      return null;
    }
  }

  Future<bool> createProduct({
    required int categoryId,
    required String name,
    required String brand,
    required String model,
    required String sku,
    required double price,
    String? imgUrl,
    String? description,
  }) async {
    isSubmitting.value = true;
    try {
      await _productService.createProduct(
        categoryId: categoryId,
        name: name,
        brand: brand,
        model: model,
        sku: sku,
        price: price,
        imgUrl: imgUrl,
        description: description,
      );
      await fetchProducts(refresh: true);
      await fetchLowStockProducts();
      if (Get.isRegistered<CategoryController>()) {
        Get.find<CategoryController>().fetchCategories(refresh: true);
      }
      AppSnackbar.success('Success', 'Product created successfully.');
      return true;
    } on ApiException catch (e) {
      AppSnackbar.error('Create Failed', e.message);
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<bool> updateProduct({
    required int id,
    required int categoryId,
    required String name,
    required String brand,
    required String model,
    required String sku,
    required double price,
    String? imgUrl,
    String? description,
  }) async {
    isSubmitting.value = true;
    try {
      final updated = await _productService.updateProduct(
        id: id,
        categoryId: categoryId,
        name: name,
        brand: brand,
        model: model,
        sku: sku,
        price: price,
        imgUrl: imgUrl,
        description: description,
      );
      final idx = products.indexWhere((p) => p.id == id);
      if (idx != -1) {
        products[idx] = updated;
      } else {
        await fetchProducts(refresh: true);
      }
      await fetchLowStockProducts();
      if (Get.isRegistered<CategoryController>()) {
        Get.find<CategoryController>().fetchCategories(refresh: true);
      }
      AppSnackbar.success('Success', 'Product updated successfully.');
      return true;
    } on ApiException catch (e) {
      AppSnackbar.error('Update Failed', e.message);
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<bool> deleteProduct(int id) async {
    isSubmitting.value = true;
    try {
      final message = await _productService.deleteProduct(id);
      products.removeWhere((p) => p.id == id);
      lowStockProducts.removeWhere((p) => p.id == id);
      if (total.value > 0) {
        total.value = total.value - 1;
      }
      if (Get.isRegistered<CategoryController>()) {
        Get.find<CategoryController>().fetchCategories(refresh: true);
      }
      AppSnackbar.success('Deleted', message);
      return true;
    } on ApiException catch (e) {
      AppSnackbar.error('Cannot Delete', e.message);
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  void applyLocalStockDelta(int productId, String type, int quantity) {
    final idx = products.indexWhere((p) => p.id == productId);
    if (idx == -1) return;
    final current = products[idx];
    final nextQuantity = type.toUpperCase() == 'IN'
        ? current.quantity + quantity
        : (current.quantity - quantity).clamp(0, 1 << 30);
    products[idx] = current.copyWith(quantity: nextQuantity);
    final lowIdx = lowStockProducts.indexWhere((p) => p.id == productId);
    if (lowIdx != -1) {
      if (nextQuantity <= lowStockThreshold) {
        lowStockProducts[lowIdx] =
            lowStockProducts[lowIdx].copyWith(quantity: nextQuantity);
      } else {
        lowStockProducts.removeAt(lowIdx);
      }
    } else if (nextQuantity <= lowStockThreshold) {
      lowStockProducts.add(products[idx]);
    }
  }
}
