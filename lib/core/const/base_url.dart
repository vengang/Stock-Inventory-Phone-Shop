import 'package:flutter/foundation.dart';

class BaseURL {
  static String get base {
    // Web (Chrome, Edge, etc.)
    if (kIsWeb) {
      return 'http://127.0.0.1:8000';
    }

    // Mobile / Desktop
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'http://10.0.2.2:8000'; // Android Emulator
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
        return 'http://127.0.0.1:8000';
      default:
        return 'http://127.0.0.1:8000';
    }
  }
}

class ApiEndpoints {
  static const String login = '/api/login';
  static const String logout = '/api/logout';
  static const String me = '/api/me';

  static const String products = '/api/products';
  static const String lowStockProducts = '/api/products/low-stock';
  static String productDetail(int id) => '/api/products/$id';

  static const String categories = '/api/categories';
  static String categoryDetail(int id) => '/api/categories/$id';

  static const String stockTransactions = '/api/stock-transactions';
  static String stockTransactionDetail(int id) => '/api/stock-transactions/$id';

  static const String stockReport = '/api/reports/stock';
}
