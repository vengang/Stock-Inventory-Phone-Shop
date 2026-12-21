class ApiException implements Exception {
  final int statusCode;
  final String message;
  final Map<String, List<String>> fieldErrors;

  const ApiException({
    required this.statusCode,
    required this.message,
    this.fieldErrors = const {},
  });

  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isConflict => statusCode == 409;
  bool get isValidationError => statusCode == 422;

  String? firstFieldError(String field) {
    final errors = fieldErrors[field];
    if (errors != null && errors.isNotEmpty) {
      return errors.first;
    }
    return null;
  }

  @override
  String toString() => message;
}
