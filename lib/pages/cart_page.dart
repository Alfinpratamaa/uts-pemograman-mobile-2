import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/cart_controller.dart';

class CartPage extends StatelessWidget {
  final CartController cartController = Get.find<CartController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Keranjang')),
      body: Obx(() {
        if (cartController.cartItems.isEmpty) {
          return Center(child: Text('Keranjang kosong'));
        }
        return ListView.builder(
          itemCount: cartController.cartItems.length,
          itemBuilder: (context, index) {
            var item = cartController.cartItems[index];
            return ListTile(
              leading: Checkbox(
                value: item.selected,
                onChanged: (_) => cartController.toggleSelection(item),
              ),
              title: Text(item.product.title),
              subtitle: Text('\$${item.product.price} x ${item.quantity}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(Icons.remove),
                    onPressed: () => cartController.decreaseQuantity(item),
                  ),
                  IconButton(
                    icon: Icon(Icons.add),
                    onPressed: () => cartController.increaseQuantity(item),
                  ),
                ],
              ),
            );
          },
        );
      }),
    );
  }
}
