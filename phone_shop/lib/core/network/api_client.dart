import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:phone_shop/core/const/base_url.dart';
import 'package:phone_shop/core/network/api_exception.dart';
import 'package:phone_shop/core/storage/token_storage.dart';

typedef TokenProvider = Future<String?> Function();

class ApiClient {
  final http.Client _client;
  final Duration timeout;
  final void Function()? onUnauthorized;
  final TokenProvider _tokenProvider;

  ApiClient({
    http.Client? client,
    this.timeout = const Duration(seconds: 20),
    this.onUnauthorized,
    TokenProvider? tokenProvider,
  })  : _client = client ?? http.Client(),
        _tokenProvider = tokenProvider ?? TokenStorage.getToken;

  Future<Map<String, String>> _headers({
    String? token,
    bool includeAuth = true,
  }) async {
    String? resolvedToken = token;
    if (resolvedToken == null && includeAuth) {
      try {
        resolvedToken = await _tokenProvider();
      } catch (_) {
        resolvedToken = null;
      }
    }

    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (resolvedToken != null && resolvedToken.isNotEmpty)
        'Authorization': 'Bearer $resolvedToken',
    };
  }

  Uri _buildUri(String endpoint, [Map<String, dynamic>? queryParameters]) {
    final baseUri = Uri.parse('${BaseURL.base}$endpoint');
    if (queryParameters == null || queryParameters.isEmpty) {
      return baseUri;
    }
    final stringParams = <String, String>{};
    queryParameters.forEach((key, value) {
      if (value != null) {
        stringParams[key] = value.toString();
      }
    });
    return baseUri.replace(queryParameters: stringParams);
  }

  Future<dynamic> get(
    String endpoint, {
    String? token,
    Map<String, dynamic>? queryParameters,
    bool includeAuth = true,
  }) async {
    final url = _buildUri(endpoint, queryParameters);
    final headers = await _headers(token: token, includeAuth: includeAuth);
    return _send(
      () => _client.get(url, headers: headers).timeout(timeout),
      handleUnauthorized: includeAuth,
    );
  }

  Future<dynamic> post(
    String endpoint, {
    Map<String, dynamic>? body,
    String? token,
    bool includeAuth = true,
  }) async {
    final url = _buildUri(endpoint);
    final headers = await _headers(token: token, includeAuth: includeAuth);
    return _send(
      () => _client
          .post(url, headers: headers, body: jsonEncode(body ?? {}))
          .timeout(timeout),
      handleUnauthorized: includeAuth,
    );
  }

  Future<dynamic> put(
    String endpoint, {
    required Map<String, dynamic> body,
    String? token,
    bool includeAuth = true,
  }) async {
    final url = _buildUri(endpoint);
    final headers = await _headers(token: token, includeAuth: includeAuth);
    return _send(
      () => _client
          .put(url, headers: headers, body: jsonEncode(body))
          .timeout(timeout),
      handleUnauthorized: includeAuth,
    );
  }

  Future<dynamic> delete(
    String endpoint, {
    String? token,
    bool includeAuth = true,
  }) async {
    final url = _buildUri(endpoint);
    final headers = await _headers(token: token, includeAuth: includeAuth);
    return _send(
      () => _client.delete(url, headers: headers).timeout(timeout),
      handleUnauthorized: includeAuth,
    );
  }

  Future<dynamic> _send(
    Future<http.Response> Function() requestFn, {
    required bool handleUnauthorized,
  }) async {
    try {
      final response = await requestFn();
      return _handleResponse(response, handleUnauthorized: handleUnauthorized);
    } on ApiException {
      rethrow;
    } on SocketException {
      throw const ApiException(
        statusCode: 0,
        message: 'Cannot reach server. Please check your network connection.',
      );
    } on TimeoutException {
      throw const ApiException(
        statusCode: 408,
        message: 'Request timed out. Please try again.',
      );
    } on http.ClientException catch (e) {
      throw ApiException(
        statusCode: 0,
        message: 'Connection error: ${e.message}',
      );
    } catch (e) {
      throw ApiException(
        statusCode: 0,
        message: 'Unexpected error: $e',
      );
    }
  }

  dynamic _handleResponse(
    http.Response response, {
    required bool handleUnauthorized,
  }) {
    dynamic data;
    if (response.body.isNotEmpty) {
      try {
        data = jsonDecode(response.body);
      } catch (_) {
        data = null;
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    }

    if (response.statusCode == 401 && handleUnauthorized) {
      onUnauthorized?.call();
    }

    final fieldErrors = <String, List<String>>{};
    String message = 'Request failed (${response.statusCode})';

    if (data is Map<String, dynamic>) {
      if (data['message'] is String && (data['message'] as String).isNotEmpty) {
        message = data['message'] as String;
      }
      if (data['errors'] is Map) {
        final rawErrors = data['errors'] as Map;
        rawErrors.forEach((key, value) {
          if (value is List) {
            fieldErrors[key.toString()] =
                value.map((item) => item.toString()).toList();
          } else if (value != null) {
            fieldErrors[key.toString()] = [value.toString()];
          }
        });
        if (fieldErrors.isNotEmpty) {
          final firstList = fieldErrors.values.first;
          if (firstList.isNotEmpty) {
            message = firstList.first;
          }
        }
      }
    }

    throw ApiException(
      statusCode: response.statusCode,
      message: message,
      fieldErrors: fieldErrors,
    );
  }

  void close() => _client.close();
}
