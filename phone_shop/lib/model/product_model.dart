import 'package:phone_shop/model/category_model.dart';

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

DateTime? _parseDateTime(dynamic value) {
  if (value is String && value.isNotEmpty) {
    return DateTime.tryParse(value)?.toLocal();
  }
  return null;
}

class ProductModel {
  final int id;
  final int categoryId;
  final String name;
  final String brand;
  final String model;
  final String sku;
  final double price;
  final int quantity;
  final String? imgUrl;
  final String? description;
  final CategoryModel? category;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ProductModel({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.brand,
    required this.model,
    required this.sku,
    required this.price,
    required this.quantity,
    this.imgUrl,
    this.description,
    this.category,
    this.createdAt,
    this.updatedAt,
  });

  bool get isOutOfStock => quantity <= 0;
  bool get isLowStock => quantity > 0 && quantity <= 5;

  ProductModel copyWith({
    int? id,
    int? categoryId,
    String? name,
    String? brand,
    String? model,
    String? sku,
    double? price,
    int? quantity,
    String? imgUrl,
    String? description,
    CategoryModel? category,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ProductModel(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      sku: sku ?? this.sku,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      imgUrl: imgUrl ?? this.imgUrl,
      description: description ?? this.description,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final rawImgUrl = (json['img_url'] ?? json['imgUrl'])?.toString().trim();
    return ProductModel(
      id: _parseInt(json['id']),
      categoryId: _parseInt(json['category_id']),
      name: (json['name'] ?? '').toString(),
      brand: (json['brand'] ?? '').toString(),
      model: (json['model'] ?? '').toString(),
      sku: (json['sku'] ?? '').toString(),
      price: _parseDouble(json['price']),
      quantity: _parseInt(json['quantity']),
      imgUrl: rawImgUrl != null && rawImgUrl.isNotEmpty ? rawImgUrl : null,
      description: json['description']?.toString(),
      category: json['category'] is Map
          ? CategoryModel.fromJson(
              Map<String, dynamic>.from(json['category'] as Map),
            )
          : null,
      createdAt: _parseDateTime(json['created_at']),
      updatedAt: _parseDateTime(json['updated_at']),
    );
  }
}
