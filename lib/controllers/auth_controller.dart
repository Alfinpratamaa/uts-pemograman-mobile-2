import 'package:get/get.dart';
import '../services/api_service.dart';

class AuthController extends GetxController {
  var isLoggedIn = false.obs;
  var isLoading = false.obs;
  var currentUser = Rxn<Map<String, dynamic>>();
  var isAdmin = false.obs;

  @override
  void onInit() {
    super.onInit();
    checkLoginStatus();
  }

  Future<void> checkLoginStatus() async {
    isLoggedIn.value = await ApiService.isLoggedIn();
    if (isLoggedIn.value) {
      currentUser.value = await ApiService.getCurrentUser();
      isAdmin.value = currentUser.value?['role'] == 'admin';
    }
  }

  Future<bool> login(String email, String password) async {
    try {
      isLoading(true);
      final result = await ApiService.login(email, password);
      currentUser.value = result['user'];
      isLoggedIn.value = true;
      isAdmin.value = currentUser.value?['role'] == 'admin';
      return true;
    } catch (e) {
      Get.snackbar('Error', e.toString().replaceAll('Exception: ', ''));
      return false;
    } finally {
      isLoading(false);
    }
  }

  Future<bool> register(String email, String password, String fullName) async {
    try {
      isLoading(true);
      final result = await ApiService.register(email, password, fullName);
      currentUser.value = result['user'];
      isLoggedIn.value = true;
      isAdmin.value = currentUser.value?['role'] == 'admin';
      return true;
    } catch (e) {
      Get.snackbar('Error', e.toString().replaceAll('Exception: ', ''));
      return false;
    } finally {
      isLoading(false);
    }
  }

  Future<void> logout() async {
    await ApiService.logout();
    currentUser.value = null;
    isLoggedIn.value = false;
    isAdmin.value = false;
  }
}
