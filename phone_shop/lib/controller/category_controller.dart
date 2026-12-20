import 'package:get/get.dart';
import 'package:phone_shop/core/network/api_exception.dart';
import 'package:phone_shop/core/utils/app_snackbar.dart';
import 'package:phone_shop/model/category_model.dart';
import 'package:phone_shop/service/category_service.dart';

class CategoryController extends GetxController {
  final CategoryService _categoryService;

  CategoryController(this._categoryService);

  final RxList<CategoryModel> categories = <CategoryModel>[].obs;
  final RxList<CategoryModel> allCategories = <CategoryModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool isSubmitting = false.obs;
  final RxnString errorMessage = RxnString();
  final RxInt currentPage = 1.obs;
  final RxInt lastPage = 1.obs;
  final RxInt total = 0.obs;

  bool get hasMore => currentPage.value < lastPage.value;

  @override
  void onInit() {
    super.onInit();
    fetchCategories(refresh: true);
    fetchAllCategories();
  }

  Future<void> fetchCategories({bool refresh = false}) async {
    if (refresh) {
      currentPage.value = 1;
    }
    isLoading.value = true;
    errorMessage.value = null;

    try {
      final result = await _categoryService.getCategories(page: 1);
      categories.assignAll(result.data);
      currentPage.value = result.currentPage;
      lastPage.value = result.lastPage;
      total.value = result.total;
    } on ApiException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Failed to load categories.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadMoreCategories() async {
    if (isLoadingMore.value || !hasMore) return;

    isLoadingMore.value = true;
    try {
      final nextPage = currentPage.value + 1;
      final result = await _categoryService.getCategories(page: nextPage);
      categories.addAll(result.data);
      currentPage.value = result.currentPage;
      lastPage.value = result.lastPage;
      total.value = result.total;
    } on ApiException catch (e) {
      AppSnackbar.error('Load More Failed', e.message);
    } finally {
      isLoadingMore.value = false;
    }
  }

  Future<void> fetchAllCategories() async {
    try {
      final list = await _categoryService.getAllCategories();
      allCategories.assignAll(list);
    } catch (_) {
      // Keep existing dropdown list if background fetch fails
    }
  }

  Future<bool> createCategory({
    required String name,
    String? description,
  }) async {
    isSubmitting.value = true;
    try {
      await _categoryService.createCategory(
        name: name,
        description: description,
      );
      await Future.wait([
        fetchCategories(refresh: true),
        fetchAllCategories(),
      ]);
      AppSnackbar.success('Success', 'Category created successfully.');
      return true;
    } on ApiException catch (e) {
      AppSnackbar.error('Create Failed', e.message);
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<bool> updateCategory({
    required int id,
    required String name,
    String? description,
  }) async {
    isSubmitting.value = true;
    try {
      await _categoryService.updateCategory(
        id: id,
        name: name,
        description: description,
      );
      await Future.wait([
        fetchCategories(refresh: true),
        fetchAllCategories(),
      ]);
      AppSnackbar.success('Success', 'Category updated successfully.');
      return true;
    } on ApiException catch (e) {
      AppSnackbar.error('Update Failed', e.message);
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<bool> deleteCategory(int id) async {
    isSubmitting.value = true;
    try {
      final message = await _categoryService.deleteCategory(id);
      categories.removeWhere((c) => c.id == id);
      allCategories.removeWhere((c) => c.id == id);
      if (total.value > 0) {
        total.value = total.value - 1;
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
}
