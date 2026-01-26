import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/wishlist_controller.dart';
import '../controllers/auth_controller.dart';
import '../widgets/product_card.dart';

class WishlistPage extends StatelessWidget {
  final WishlistController wishlistController = Get.find<WishlistController>();
  final AuthController authController = Get.find<AuthController>();

  WishlistPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Fetch wishlist when page opens
    if (authController.isLoggedIn.value) {
      wishlistController.fetchWishlist();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('My Wishlist'),
        centerTitle: true,
      ),
      body: Obx(() {
        if (!authController.isLoggedIn.value) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.favorite_border, size: 80, color: Colors.grey),
                SizedBox(height: 16),
                Text(
                  'Please login to view your wishlist',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
                SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => Get.toNamed('/login'),
                  child: Text('Login'),
                ),
              ],
            ),
          );
        }

        if (wishlistController.isLoading.value) {
          return Center(child: CircularProgressIndicator());
        }

        if (wishlistController.wishlistItems.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.favorite_border, size: 80, color: Colors.grey),
                SizedBox(height: 16),
                Text(
                  'Your wishlist is empty',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Text(
                  'Start adding some products!',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => wishlistController.fetchWishlist(),
          child: GridView.builder(
            padding: EdgeInsets.all(12),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.7,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: wishlistController.wishlistItems.length,
            itemBuilder: (context, index) {
              return ProductCard(product: wishlistController.wishlistItems[index]);
            },
          ),
        );
      }),
    );
  }
}
