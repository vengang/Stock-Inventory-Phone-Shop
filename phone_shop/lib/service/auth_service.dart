import 'package:phone_shop/core/const/base_url.dart';
import 'package:phone_shop/core/network/api_client.dart';
import 'package:phone_shop/model/user_model.dart';

class AuthService {
  final ApiClient _apiClient;

  AuthService(this._apiClient);

  Future<LoginResponse> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.post(
      ApiEndpoints.login,
      includeAuth: false,
      body: {
        'email': email.trim(),
        'password': password,
      },
    );
    return LoginResponse.fromJson(Map<String, dynamic>.from(response as Map));
  }

  Future<UserModel> me() async {
    final response = await _apiClient.get(ApiEndpoints.me);
    final map = Map<String, dynamic>.from(response as Map);
    final userMap = map['user'] is Map
        ? Map<String, dynamic>.from(map['user'] as Map)
        : map;
    return UserModel.fromJson(userMap);
  }

  Future<void> logout() async {
    await _apiClient.post(ApiEndpoints.logout);
  }
}
