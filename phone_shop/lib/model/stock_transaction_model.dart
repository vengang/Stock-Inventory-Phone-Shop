import 'package:phone_shop/model/product_model.dart';
import 'package:phone_shop/model/user_model.dart';

int _parseInt(dynamic value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}

DateTime? _parseDateTime(dynamic value) {
  if (value is String && value.isNotEmpty) {
    return DateTime.tryParse(value)?.toLocal();
  }
  return null;
}

class StockTransactionModel {
  final int id;
  final int productId;
  final int createdBy;
  final String type;
  final int quantity;
  final String? note;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final ProductModel? product;
  final UserModel? creator;

  const StockTransactionModel({
    required this.id,
    required this.productId,
    required this.createdBy,
    required this.type,
    required this.quantity,
    this.note,
    this.createdAt,
    this.updatedAt,
    this.product,
    this.creator,
  });

  bool get isStockIn => type.toUpperCase() == 'IN';
  bool get isStockOut => type.toUpperCase() == 'OUT';

  factory StockTransactionModel.fromJson(Map<String, dynamic> json) {
    return StockTransactionModel(
      id: _parseInt(json['id']),
      productId: _parseInt(json['product_id']),
      createdBy: _parseInt(json['created_by']),
      type: (json['type'] ?? '').toString().toUpperCase(),
      quantity: _parseInt(json['quantity']),
      note: json['note']?.toString(),
      createdAt: _parseDateTime(json['created_at']),
      updatedAt: _parseDateTime(json['updated_at']),
      product: json['product'] is Map
          ? ProductModel.fromJson(
              Map<String, dynamic>.from(json['product'] as Map),
            )
          : null,
      creator: json['creator'] is Map
          ? UserModel.fromJson(
              Map<String, dynamic>.from(json['creator'] as Map),
            )
          : null,
    );
  }
}
