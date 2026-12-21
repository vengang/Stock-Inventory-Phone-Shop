import 'package:phone_shop/core/const/base_url.dart';
import 'package:phone_shop/core/network/api_client.dart';
import 'package:phone_shop/model/paginated_response.dart';
import 'package:phone_shop/model/product_model.dart';

class ProductService {
  final ApiClient _apiClient;

  ProductService(this._apiClient);

  Future<PaginatedResponse<ProductModel>> getProducts({int page = 1}) async {
    final response = await _apiClient.get(
      ApiEndpoints.products,
      queryParameters: {'page': page},
    );
    return PaginatedResponse.fromJson(
      Map<String, dynamic>.from(response as Map),
      ProductModel.fromJson,
    );
  }

  Future<List<ProductModel>> getAllProducts() async {
    final allItems = <ProductModel>[];
    var page = 1;
    var hasMore = true;

    while (hasMore) {
      final result = await getProducts(page: page);
      allItems.addAll(result.data);
      hasMore = result.hasMore;
      page++;
    }

    return allItems;
  }

  Future<List<ProductModel>> getLowStockProducts({int threshold = 5}) async {
    final response = await _apiClient.get(
      ApiEndpoints.lowStockProducts,
      queryParameters: {'threshold': threshold},
    );
    final map = Map<String, dynamic>.from(response as Map);
    final rawList = map['data'] as List<dynamic>? ?? const [];
    return rawList
        .map(
          (item) => ProductModel.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList();
  }

  Future<ProductModel> getProduct(int id) async {
    final response = await _apiClient.get(ApiEndpoints.productDetail(id));
    final map = Map<String, dynamic>.from(response as Map);
    final data = map['data'] is Map
        ? Map<String, dynamic>.from(map['data'] as Map)
        : map;
    return ProductModel.fromJson(data);
  }

  Future<ProductModel> createProduct({
    required int categoryId,
    required String name,
    required String brand,
    required String model,
    required String sku,
    required double price,
    String? imgUrl,
    String? description,
  }) async {
    final response = await _apiClient.post(
      ApiEndpoints.products,
      body: {
        'category_id': categoryId,
        'name': name.trim(),
        'brand': brand.trim(),
        'model': model.trim(),
        'sku': sku.trim(),
        'price': price,
        'img_url':
            imgUrl != null && imgUrl.trim().isNotEmpty ? imgUrl.trim() : null,
        'description':
            description != null && description.trim().isNotEmpty
                ? description.trim()
                : null,
      },
    );
    final map = Map<String, dynamic>.from(response as Map);
    return ProductModel.fromJson(
      Map<String, dynamic>.from(map['data'] as Map),
    );
  }

  Future<ProductModel> updateProduct({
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
    final response = await _apiClient.put(
      ApiEndpoints.productDetail(id),
      body: {
        'category_id': categoryId,
        'name': name.trim(),
        'brand': brand.trim(),
        'model': model.trim(),
        'sku': sku.trim(),
        'price': price,
        'img_url':
            imgUrl != null && imgUrl.trim().isNotEmpty ? imgUrl.trim() : null,
        'description':
            description != null && description.trim().isNotEmpty
                ? description.trim()
                : null,
      },
    );
    final map = Map<String, dynamic>.from(response as Map);
    return ProductModel.fromJson(
      Map<String, dynamic>.from(map['data'] as Map),
    );
  }

  Future<String> deleteProduct(int id) async {
    final response = await _apiClient.delete(ApiEndpoints.productDetail(id));
    if (response is Map && response['message'] is String) {
      return response['message'] as String;
    }
    return 'Product deleted successfully.';
  }
}
