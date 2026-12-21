import 'package:phone_shop/model/stock_transaction_model.dart';

int _parseInt(dynamic value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}

double _parseDouble(dynamic value, {double fallback = 0.0}) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? fallback;
  return fallback;
}

class StockReportSummary {
  final int totalTransactions;
  final int stockInCount;
  final int stockOutCount;
  final int totalInQuantity;
  final int totalOutQuantity;
  final int netQuantity;
  final double stockInValue;
  final double stockOutValue;
  final int lowStockCount;
  final int outOfStockCount;

  const StockReportSummary({
    required this.totalTransactions,
    required this.stockInCount,
    required this.stockOutCount,
    required this.totalInQuantity,
    required this.totalOutQuantity,
    required this.netQuantity,
    required this.stockInValue,
    required this.stockOutValue,
    required this.lowStockCount,
    required this.outOfStockCount,
  });

  factory StockReportSummary.fromJson(Map<String, dynamic> json) {
    return StockReportSummary(
      totalTransactions: _parseInt(json['total_transactions']),
      stockInCount: _parseInt(json['stock_in_count']),
      stockOutCount: _parseInt(json['stock_out_count']),
      totalInQuantity: _parseInt(json['total_in_quantity']),
      totalOutQuantity: _parseInt(json['total_out_quantity']),
      netQuantity: _parseInt(json['net_quantity']),
      stockInValue: _parseDouble(json['stock_in_value']),
      stockOutValue: _parseDouble(json['stock_out_value']),
      lowStockCount: _parseInt(json['low_stock_count']),
      outOfStockCount: _parseInt(json['out_of_stock_count']),
    );
  }
}

class StockReportBreakdownItem {
  final String key;
  final String label;
  final int transactionsCount;
  final int inQuantity;
  final int outQuantity;
  final int netQuantity;
  final double inValue;
  final double outValue;

  const StockReportBreakdownItem({
    required this.key,
    required this.label,
    required this.transactionsCount,
    required this.inQuantity,
    required this.outQuantity,
    required this.netQuantity,
    required this.inValue,
    required this.outValue,
  });

  factory StockReportBreakdownItem.fromJson(Map<String, dynamic> json) {
    return StockReportBreakdownItem(
      key: (json['key'] ?? '').toString(),
      label: (json['label'] ?? '').toString(),
      transactionsCount: _parseInt(json['transactions_count']),
      inQuantity: _parseInt(json['in_quantity']),
      outQuantity: _parseInt(json['out_quantity']),
      netQuantity: _parseInt(json['net_quantity']),
      inValue: _parseDouble(json['in_value']),
      outValue: _parseDouble(json['out_value']),
    );
  }
}

class StockReportProductItem {
  final int productId;
  final String name;
  final String brand;
  final String model;
  final String sku;
  final String? imgUrl;
  final int currentQuantity;
  final int inQuantity;
  final int outQuantity;
  final double inValue;
  final double outValue;

  const StockReportProductItem({
    required this.productId,
    required this.name,
    required this.brand,
    required this.model,
    required this.sku,
    this.imgUrl,
    required this.currentQuantity,
    required this.inQuantity,
    required this.outQuantity,
    required this.inValue,
    required this.outValue,
  });

  factory StockReportProductItem.fromJson(Map<String, dynamic> json) {
    final rawImgUrl = (json['img_url'] ?? json['imgUrl'])?.toString().trim();
    return StockReportProductItem(
      productId: _parseInt(json['product_id']),
      name: (json['name'] ?? '').toString(),
      brand: (json['brand'] ?? '').toString(),
      model: (json['model'] ?? '').toString(),
      sku: (json['sku'] ?? '').toString(),
      imgUrl: rawImgUrl != null && rawImgUrl.isNotEmpty ? rawImgUrl : null,
      currentQuantity: _parseInt(json['current_quantity']),
      inQuantity: _parseInt(json['in_quantity']),
      outQuantity: _parseInt(json['out_quantity']),
      inValue: _parseDouble(json['in_value']),
      outValue: _parseDouble(json['out_value']),
    );
  }
}

class StockReportModel {
  final String period;
  final String label;
  final String startDate;
  final String endDate;
  final int threshold;
  final StockReportSummary summary;
  final List<StockReportBreakdownItem> breakdown;
  final List<StockReportProductItem> topProducts;
  final List<StockTransactionModel> transactions;

  const StockReportModel({
    required this.period,
    required this.label,
    required this.startDate,
    required this.endDate,
    required this.threshold,
    required this.summary,
    required this.breakdown,
    required this.topProducts,
    required this.transactions,
  });

  factory StockReportModel.fromJson(Map<String, dynamic> json) {
    final rawBreakdown = json['breakdown'] as List<dynamic>? ?? const [];
    final rawProducts = json['top_products'] as List<dynamic>? ?? const [];
    final rawTransactions = json['transactions'] as List<dynamic>? ?? const [];

    return StockReportModel(
      period: (json['period'] ?? 'daily').toString(),
      label: (json['label'] ?? '').toString(),
      startDate: (json['start_date'] ?? '').toString(),
      endDate: (json['end_date'] ?? '').toString(),
      threshold: _parseInt(json['threshold'], fallback: 5),
      summary: StockReportSummary.fromJson(
        Map<String, dynamic>.from(json['summary'] as Map? ?? const {}),
      ),
      breakdown: rawBreakdown
          .map(
            (e) => StockReportBreakdownItem.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList(),
      topProducts: rawProducts
          .map(
            (e) => StockReportProductItem.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList(),
      transactions: rawTransactions
          .map(
            (e) => StockTransactionModel.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList(),
    );
  }
}
