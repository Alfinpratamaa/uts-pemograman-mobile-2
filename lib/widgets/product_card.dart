import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/product_model.dart';
import '../controllers/cart_controller.dart';
import '../pages/product_detail_page.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final CartController cartController = Get.find<CartController>();

  ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.to(() => ProductDetailPage(product: product)),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Hero(
                  tag: 'product_${product.id}',
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      product.image,
                      fit: BoxFit.cover,
                      alignment: Alignment.center,
                      width: double.maxFinite,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 8),
              Text(
                product.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 4),
              Text(
                '\$${product.price}',
                style: TextStyle(color: Colors.deepPurple, fontSize: 16),
              ),
              SizedBox(height: 8),
              Obx(() {
                var existing = cartController.cartItems.firstWhereOrNull(
                  (item) => item.product.id == product.id,
                );
                return existing == null
                    ? ElevatedButton(
                        onPressed: () => cartController.addToCart(product),
                        child: Text('Add to Cart'),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            icon: Icon(Icons.remove),
                            onPressed: () =>
                                cartController.decreaseQuantity(existing),
                          ),
                          Text('${existing.quantity}'),
                          IconButton(
                            icon: Icon(Icons.add),
                            onPressed: () =>
                                cartController.increaseQuantity(existing),
                          ),
                        ],
                      );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
