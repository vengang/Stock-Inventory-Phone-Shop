import 'package:phone_shop/core/const/base_url.dart';
import 'package:phone_shop/core/network/api_client.dart';
import 'package:phone_shop/model/stock_report_model.dart';

class ReportService {
  final ApiClient _apiClient;

  ReportService(this._apiClient);

  Future<StockReportModel> getStockReport({
    required String period,
    DateTime? date,
    int? month,
    int? year,
    int threshold = 5,
  }) async {
    final params = <String, dynamic>{
      'period': period,
      'threshold': threshold,
    };

    if (period == 'daily' && date != null) {
      final y = date.year.toString().padLeft(4, '0');
      final m = date.month.toString().padLeft(2, '0');
      final d = date.day.toString().padLeft(2, '0');
      params['date'] = '$y-$m-$d';
    } else if (period == 'monthly') {
      if (month != null) params['month'] = month;
      if (year != null) params['year'] = year;
    } else if (period == 'yearly') {
      if (year != null) params['year'] = year;
    }

    final response = await _apiClient.get(
      ApiEndpoints.stockReport,
      queryParameters: params,
    );
    return StockReportModel.fromJson(
      Map<String, dynamic>.from(response as Map),
    );
  }
}
