import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/cart_controller.dart';

class CheckoutPage extends StatelessWidget {
  final CartController cartController = Get.find<CartController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Checkout')),
      body: Obx(() {
        var selectedItems = cartController.cartItems
            .where((item) => item.selected)
            .toList();
        if (selectedItems.isEmpty) {
          return Center(child: Text('Tidak ada item yang dipilih'));
        }
        return Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: selectedItems.length,
                itemBuilder: (context, index) {
                  var item = selectedItems[index];
                  return ListTile(
                    title: Text(item.product.title),
                    subtitle: Text(
                      '\$${item.product.price} x ${item.quantity}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(Icons.remove),
                          onPressed: () =>
                              cartController.decreaseQuantity(item),
                        ),
                        IconButton(
                          icon: Icon(Icons.add),
                          onPressed: () =>
                              cartController.increaseQuantity(item),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Divider(),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Text(
                    'Total: \$${cartController.totalPrice.toStringAsFixed(2)}',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      Get.snackbar('Checkout', 'Pesanan berhasil dibuat!');
                      cartController.cartItems.clear();
                    },
                    child: Text('Konfirmasi Pesanan'),
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }
}
