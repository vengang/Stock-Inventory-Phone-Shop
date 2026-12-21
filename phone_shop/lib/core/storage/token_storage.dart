import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  // save token
  static Future<void> saveToken(String token) async {
    await _storage.write(key: 'auth_token', value: token);
  }

  // retrieve token
  static Future<String?> getToken() async {
    return await _storage.read(key: 'auth_token');
  }

  // delete token
  static Future<void> deleteToken() async {
    await _storage.delete(key: 'auth_token');
  }
}
