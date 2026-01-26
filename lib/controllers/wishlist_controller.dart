import 'package:get/get.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';

class WishlistController extends GetxController {
  var wishlistItems = <Product>[].obs;
  var wishlistIds = <int>[].obs;
  var isLoading = false.obs;

  Future<void> fetchWishlist() async {
    try {
      isLoading(true);
      final items = await ApiService.fetchWishlist();
      wishlistItems.value = items;
      wishlistIds.value = items.map((p) => p.id).toList();
    } catch (e) {
      print('Error fetching wishlist: $e');
    } finally {
      isLoading(false);
    }
  }

  bool isInWishlist(int productId) {
    return wishlistIds.contains(productId);
  }

  Future<void> toggleWishlist(Product product) async {
    try {
      if (isInWishlist(product.id)) {
        await ApiService.removeFromWishlist(product.id);
        wishlistItems.removeWhere((p) => p.id == product.id);
        wishlistIds.remove(product.id);
        Get.snackbar('Wishlist', 'Removed from wishlist');
      } else {
        await ApiService.addToWishlist(product.id);
        wishlistItems.add(product);
        wishlistIds.add(product.id);
        Get.snackbar('Wishlist', 'Added to wishlist');
      }
    } catch (e) {
      Get.snackbar('Error', e.toString().replaceAll('Exception: ', ''));
    }
  }

  void clearWishlist() {
    wishlistItems.clear();
    wishlistIds.clear();
  }
}
