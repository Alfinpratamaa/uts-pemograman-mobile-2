import 'package:get/get.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';

class ProductController extends GetxController {
  var products = <Product>[].obs;
  var categories = <String>[].obs;
  var isLoading = true.obs;

  var searchQuery = ''.obs;
  var selectedCategory = 'All'.obs;
  var sortOrder = 'Default'.obs;

  @override
  void onInit() {
    fetchProducts();
    fetchCategories();
    super.onInit();
  }

  void fetchProducts() async {
    try {
      isLoading(true);
      products.value = await ApiService.fetchProducts();
    } finally {
      isLoading(false);
    }
  }

  void fetchCategories() async {
    categories.value = await ApiService.fetchCategories();
  }
}
