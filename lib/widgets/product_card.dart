import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/product_model.dart';
import '../controllers/cart_controller.dart';
import '../controllers/wishlist_controller.dart';
import '../controllers/auth_controller.dart';
import '../pages/product_detail_page.dart';
import '../main.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final CartController cartController = Get.find<CartController>();

  ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.to(() => ProductDetailPage(product: product)),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: RoyalTheme.gold.withValues(alpha: 0.3)),
          boxShadow: [
            BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image with Royal Frame
            Expanded(
              child: Stack(
                children: [
                  // Product Image
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                      border: Border(
                        bottom: BorderSide(color: RoyalTheme.gold.withValues(alpha: 0.5), width: 2),
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                      child: Hero(
                        tag: 'product_${product.id}',
                        child: Image.network(
                          product.image,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                          errorBuilder: (_, __, ___) => Container(
                            color: RoyalTheme.parchment,
                            child: Center(
                              child: Icon(Icons.image, size: 50, color: RoyalTheme.gold),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Wishlist Button
                  Positioned(
                    top: 8,
                    right: 8,
                    child: _buildWishlistButton(),
                  ),
                  // Royal badge
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [RoyalTheme.burgundy, RoyalTheme.darkBurgundy],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: RoyalTheme.gold, width: 1),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.verified, size: 12, color: RoyalTheme.gold),
                          SizedBox(width: 4),
                          Text(
                            'Royal',
                            style: GoogleFonts.cinzel(
                              fontSize: 9,
                              color: RoyalTheme.gold,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Product Info
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.cinzel(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: RoyalTheme.darkNavy,
                    ),
                  ),
                  SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.monetization_on, size: 16, color: RoyalTheme.gold),
                      SizedBox(width: 4),
                      Text(
                        '\$${product.price}',
                        style: GoogleFonts.cinzel(
                          color: RoyalTheme.burgundy,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  _buildCartButton(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCartButton() {
    if (Get.isRegistered<AuthController>()) {
      final authController = Get.find<AuthController>();
      if (authController.isAdmin.value) {
        return Container(
          padding: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          decoration: BoxDecoration(
            color: RoyalTheme.parchment,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: RoyalTheme.gold.withValues(alpha: 0.5)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.inventory_2, size: 14, color: RoyalTheme.navy),
              SizedBox(width: 4),
              Text(
                'Stock: ${product.stock ?? 0}',
                style: GoogleFonts.lora(color: RoyalTheme.navy, fontSize: 11),
              ),
            ],
          ),
        );
      }
    }

    return Obx(() {
      var existing = cartController.cartItems.firstWhereOrNull(
        (item) => item.product.id == product.id,
      );
      return existing == null
          ? SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => cartController.addToCart(product),
                icon: Icon(Icons.add_shopping_cart, size: 16),
                label: Text('Add to Cart', style: TextStyle(fontSize: 11)),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 8),
                ),
              ),
            )
          : Container(
              padding: EdgeInsets.symmetric(vertical: 4),
              decoration: BoxDecoration(
                color: RoyalTheme.parchment,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: RoyalTheme.gold),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: Icon(Icons.remove_circle, color: RoyalTheme.burgundy),
                    onPressed: () => cartController.decreaseQuantity(existing),
                    constraints: BoxConstraints(minWidth: 32),
                    padding: EdgeInsets.zero,
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '${existing.quantity}',
                      style: GoogleFonts.cinzel(fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.add_circle, color: RoyalTheme.burgundy),
                    onPressed: () => cartController.increaseQuantity(existing),
                    constraints: BoxConstraints(minWidth: 32),
                    padding: EdgeInsets.zero,
                  ),
                ],
              ),
            );
    });
  }

  Widget _buildWishlistButton() {
    if (!Get.isRegistered<AuthController>() || !Get.isRegistered<WishlistController>()) {
      return SizedBox.shrink();
    }

    final authController = Get.find<AuthController>();
    
    if (authController.isAdmin.value) {
      return SizedBox.shrink();
    }

    final wishlistController = Get.find<WishlistController>();

    return Obx(() {
      if (!authController.isLoggedIn.value) {
        return GestureDetector(
          onTap: () {
            Get.snackbar('Royal Notice', 'Please sign in to add favorites');
            Get.toNamed('/login');
          },
          child: Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: RoyalTheme.gold),
              boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4)],
            ),
            child: Icon(Icons.favorite_border, size: 18, color: RoyalTheme.navy),
          ),
        );
      }

      final isInWishlist = wishlistController.isInWishlist(product.id);
      return GestureDetector(
        onTap: () => wishlistController.toggleWishlist(product),
        child: Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isInWishlist ? RoyalTheme.burgundy : Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: RoyalTheme.gold, width: 2),
            boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4)],
          ),
          child: Icon(
            isInWishlist ? Icons.favorite : Icons.favorite_border,
            size: 18,
            color: isInWishlist ? RoyalTheme.gold : RoyalTheme.burgundy,
          ),
        ),
      );
    });
  }
}
