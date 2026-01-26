import 'package:get/get.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';

class ProductController extends GetxController {
  var products = <Product>[].obs;
  var categories = <Map<String, dynamic>>[].obs;
  var isLoading = true.obs;

  var searchQuery = ''.obs;
  var selectedCategoryId = Rxn<int>();
  var sortOrder = 'Default'.obs;

  @override
  void onInit() {
    fetchProducts();
    fetchCategories();
    super.onInit();
  }

  Future<void> fetchProducts() async {
    try {
      isLoading(true);
      products.value = await ApiService.fetchProducts(
        categoryId: selectedCategoryId.value,
        search: searchQuery.value.isNotEmpty ? searchQuery.value : null,
      );
    } catch (e) {
      print('Error fetching products: $e');
    } finally {
      isLoading(false);
    }
  }

  Future<void> fetchCategories() async {
    try {
      categories.value = await ApiService.fetchCategories();
    } catch (e) {
      print('Error fetching categories: $e');
    }
  }

  void filterByCategory(int? categoryId) {
    selectedCategoryId.value = categoryId;
    fetchProducts();
  }

  void search(String query) {
    searchQuery.value = query;
    fetchProducts();
  }

  List<Product> get sortedProducts {
    var sorted = List<Product>.from(products);
    
    switch (sortOrder.value) {
      case 'Harga ↑':
        sorted.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'Harga ↓':
        sorted.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'Nama A-Z':
        sorted.sort((a, b) => a.title.compareTo(b.title));
        break;
      case 'Nama Z-A':
        sorted.sort((a, b) => b.title.compareTo(a.title));
        break;
    }
    
    return sorted;
  }
}
