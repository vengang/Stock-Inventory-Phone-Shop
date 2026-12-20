import 'package:phone_shop/core/const/base_url.dart';
import 'package:phone_shop/core/network/api_client.dart';
import 'package:phone_shop/model/category_model.dart';
import 'package:phone_shop/model/paginated_response.dart';

class CategoryService {
  final ApiClient _apiClient;

  CategoryService(this._apiClient);

  Future<PaginatedResponse<CategoryModel>> getCategories({int page = 1}) async {
    final response = await _apiClient.get(
      ApiEndpoints.categories,
      queryParameters: {'page': page},
    );
    return PaginatedResponse.fromJson(
      Map<String, dynamic>.from(response as Map),
      CategoryModel.fromJson,
    );
  }

  Future<List<CategoryModel>> getAllCategories() async {
    final allItems = <CategoryModel>[];
    var page = 1;
    var hasMore = true;

    while (hasMore) {
      final result = await getCategories(page: page);
      allItems.addAll(result.data);
      hasMore = result.hasMore;
      page++;
    }

    return allItems;
  }

  Future<CategoryModel> getCategory(int id) async {
    final response = await _apiClient.get(ApiEndpoints.categoryDetail(id));
    final map = Map<String, dynamic>.from(response as Map);
    final data = map['data'] is Map
        ? Map<String, dynamic>.from(map['data'] as Map)
        : map;
    return CategoryModel.fromJson(data);
  }

  Future<CategoryModel> createCategory({
    required String name,
    String? description,
  }) async {
    final response = await _apiClient.post(
      ApiEndpoints.categories,
      body: {
        'name': name.trim(),
        'description':
            description != null && description.trim().isNotEmpty
                ? description.trim()
                : null,
      },
    );
    final map = Map<String, dynamic>.from(response as Map);
    return CategoryModel.fromJson(
      Map<String, dynamic>.from(map['data'] as Map),
    );
  }

  Future<CategoryModel> updateCategory({
    required int id,
    required String name,
    String? description,
  }) async {
    final response = await _apiClient.put(
      ApiEndpoints.categoryDetail(id),
      body: {
        'name': name.trim(),
        'description':
            description != null && description.trim().isNotEmpty
                ? description.trim()
                : null,
      },
    );
    final map = Map<String, dynamic>.from(response as Map);
    return CategoryModel.fromJson(
      Map<String, dynamic>.from(map['data'] as Map),
    );
  }

  Future<String> deleteCategory(int id) async {
    final response = await _apiClient.delete(ApiEndpoints.categoryDetail(id));
    if (response is Map && response['message'] is String) {
      return response['message'] as String;
    }
    return 'Category deleted successfully.';
  }
}
