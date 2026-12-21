int _parseInt(dynamic value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}

class PaginatedResponse<T> {
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final List<T> data;

  const PaginatedResponse({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    required this.data,
  });

  bool get hasMore => currentPage < lastPage;

  factory PaginatedResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) itemFromJson,
  ) {
    final rawList = json['data'] is List ? json['data'] as List : const [];
    final items = rawList
        .whereType<Map>()
        .map((item) => itemFromJson(Map<String, dynamic>.from(item)))
        .toList();

    return PaginatedResponse<T>(
      currentPage: _parseInt(json['current_page'], fallback: 1),
      lastPage: _parseInt(json['last_page'], fallback: 1),
      perPage: _parseInt(json['per_page'], fallback: 10),
      total: _parseInt(json['total'], fallback: items.length),
      data: items,
    );
  }
}
