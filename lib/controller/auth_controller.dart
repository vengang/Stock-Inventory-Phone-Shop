import 'package:get/get.dart';
import 'package:phone_shop/core/network/api_exception.dart';
import 'package:phone_shop/core/storage/token_storage.dart';
import 'package:phone_shop/core/utils/app_snackbar.dart';
import 'package:phone_shop/model/user_model.dart';
import 'package:phone_shop/routes/app_routes.dart';
import 'package:phone_shop/service/auth_service.dart';

class AuthController extends GetxController {
  final AuthService _authService;

  AuthController(this._authService);

  final Rxn<UserModel> currentUser = Rxn<UserModel>();
  final RxBool isLoading = false.obs;
  final RxBool isCheckingAuth = true.obs;
  final RxnString errorMessage = RxnString();

  bool get isAuthenticated => currentUser.value != null;
  bool get isAdmin => currentUser.value?.isAdmin ?? false;
  bool get isStaff => currentUser.value?.isStaff ?? false;

  Future<void> checkAuthStatus() async {
    isCheckingAuth.value = true;
    errorMessage.value = null;

    try {
      final token = await TokenStorage.getToken();
      if (token == null || token.isEmpty) {
        currentUser.value = null;
        Get.offAllNamed(AppRoutes.login);
        return;
      }

      final user = await _authService.me();
      currentUser.value = user;
      Get.offAllNamed(AppRoutes.home);
    } on ApiException {
      await TokenStorage.deleteToken();
      currentUser.value = null;
      Get.offAllNamed(AppRoutes.login);
    } catch (_) {
      await TokenStorage.deleteToken();
      currentUser.value = null;
      Get.offAllNamed(AppRoutes.login);
    } finally {
      isCheckingAuth.value = false;
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      final response = await _authService.login(
        email: email,
        password: password,
      );
      await TokenStorage.saveToken(response.token);
      currentUser.value = response.user;
      Get.offAllNamed(AppRoutes.home);
      AppSnackbar.success('Welcome', response.message);
      return true;
    } on ApiException catch (e) {
      errorMessage.value = e.message;
      return false;
    } catch (e) {
      errorMessage.value = 'Unable to sign in. Please try again.';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshProfile() async {
    try {
      final user = await _authService.me();
      currentUser.value = user;
    } catch (_) {
      // Handled silently or by 401 callback
    }
  }

  Future<void> logout() async {
    isLoading.value = true;
    try {
      await _authService.logout();
    } catch (_) {
      // Clear local session even if server token already expired
    } finally {
      await TokenStorage.deleteToken();
      currentUser.value = null;
      isLoading.value = false;
      Get.offAllNamed(AppRoutes.login);
    }
  }

  Future<void> handleUnauthorized() async {
    await TokenStorage.deleteToken();
    currentUser.value = null;
    if (Get.currentRoute != AppRoutes.login &&
        Get.currentRoute != AppRoutes.splash) {
      Get.offAllNamed(AppRoutes.login);
      AppSnackbar.error(
        'Session Expired',
        'Please sign in again to continue.',
      );
    }
  }
}
