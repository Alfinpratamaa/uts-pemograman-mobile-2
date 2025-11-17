import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/product_model.dart';
import '../controllers/cart_controller.dart';

class ProductDetailPage extends StatelessWidget {
  final Product product;
  final CartController cartController = Get.find<CartController>();

  ProductDetailPage({required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Detail Produk')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: 'product_${product.id}',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  product.image,
                  height: 250,
                  fit: BoxFit.cover,
                  width: double.maxFinite,
                  alignment: Alignment.center,
                ),
              ),
            ),
            SizedBox(height: 16),
            Text(
              product.title,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              '\$${product.price}',
              style: TextStyle(fontSize: 20, color: Colors.deepPurple),
            ),
            SizedBox(height: 16),
            Text(
              'Deskripsi:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 8),
            Text(product.description, style: TextStyle(fontSize: 16)),
            SizedBox(height: 24),
            Obx(() {
              var existing = cartController.cartItems.firstWhereOrNull(
                (item) => item.product.id == product.id,
              );
              return existing == null
                  ? ElevatedButton.icon(
                      onPressed: () => cartController.addToCart(product),
                      icon: Icon(Icons.add_shopping_cart),
                      label: Text('Tambah ke Keranjang'),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          icon: Icon(Icons.remove_circle, color: Colors.red),
                          onPressed: () =>
                              cartController.decreaseQuantity(existing),
                        ),
                        Text(
                          '${existing.quantity}',
                          style: TextStyle(fontSize: 20),
                        ),
                        IconButton(
                          icon: Icon(Icons.add_circle, color: Colors.green),
                          onPressed: () =>
                              cartController.increaseQuantity(existing),
                        ),
                      ],
                    );
            }),
          ],
        ),
      ),
    );
  }
}
