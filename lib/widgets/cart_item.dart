import 'package:flutter/material.dart';
import '../models/product_model.dart';
import 'package:get/get.dart';
import '../controllers/cart_controller.dart';

class CartItem extends StatelessWidget {
  final Product product;
  final CartController cartController = Get.find<CartController>();

  CartItem({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Image.network(
        product.image,
        width: 50,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return Center(child: CircularProgressIndicator());
        },
      ),
      title: Text(product.title),
      subtitle: Text('\$${product.price}'),
      trailing: IconButton(
        icon: Icon(Icons.delete),
        onPressed: () => cartController.removeFromCart(product),
      ),
    );
  }
}
