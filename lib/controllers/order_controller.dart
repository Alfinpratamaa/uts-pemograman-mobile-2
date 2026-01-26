import 'package:get/get.dart';
import '../services/api_service.dart';

class OrderController extends GetxController {
  var orders = <Map<String, dynamic>>[].obs;
  var isLoading = false.obs;

  Future<void> fetchOrders() async {
    try {
      isLoading(true);
      orders.value = await ApiService.fetchOrders();
    } catch (e) {
      print('Error fetching orders: $e');
    } finally {
      isLoading(false);
    }
  }

  Future<bool> createOrder(List<Map<String, dynamic>> items, String address) async {
    try {
      isLoading(true);
      await ApiService.createOrder(items, address);
      await fetchOrders();
      return true;
    } catch (e) {
      Get.snackbar('Error', e.toString().replaceAll('Exception: ', ''));
      return false;
    } finally {
      isLoading(false);
    }
  }

  void clearOrders() {
    orders.clear();
  }
}
