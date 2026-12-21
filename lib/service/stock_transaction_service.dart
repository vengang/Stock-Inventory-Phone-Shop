import 'package:phone_shop/core/const/base_url.dart';
import 'package:phone_shop/core/network/api_client.dart';
import 'package:phone_shop/model/paginated_response.dart';
import 'package:phone_shop/model/stock_transaction_model.dart';

class StockTransactionService {
  final ApiClient _apiClient;

  StockTransactionService(this._apiClient);

  Future<PaginatedResponse<StockTransactionModel>> getTransactions({
    int page = 1,
  }) async {
    final response = await _apiClient.get(
      ApiEndpoints.stockTransactions,
      queryParameters: {'page': page},
    );
    return PaginatedResponse.fromJson(
      Map<String, dynamic>.from(response as Map),
      StockTransactionModel.fromJson,
    );
  }

  Future<StockTransactionModel> getTransaction(int id) async {
    final response = await _apiClient.get(
      ApiEndpoints.stockTransactionDetail(id),
    );
    final map = Map<String, dynamic>.from(response as Map);
    final data = map['data'] is Map
        ? Map<String, dynamic>.from(map['data'] as Map)
        : map;
    return StockTransactionModel.fromJson(data);
  }

  Future<StockTransactionModel> createTransaction({
    required int productId,
    required String type,
    required int quantity,
    String? note,
  }) async {
    final response = await _apiClient.post(
      ApiEndpoints.stockTransactions,
      body: {
        'product_id': productId,
        'type': type.toUpperCase(),
        'quantity': quantity,
        'note': note != null && note.trim().isNotEmpty ? note.trim() : null,
      },
    );
    final map = Map<String, dynamic>.from(response as Map);
    final txMap = map['transaction'] is Map
        ? Map<String, dynamic>.from(map['transaction'] as Map)
        : (map['data'] is Map
            ? Map<String, dynamic>.from(map['data'] as Map)
            : map);
    return StockTransactionModel.fromJson(txMap);
  }
}
