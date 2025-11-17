import 'package:get/get.dart';
import '../models/product_model.dart';

class CartItemModel {
  final Product product;
  int quantity;
  bool selected;

  CartItemModel({
    required this.product,
    this.quantity = 1,
    this.selected = true,
  });
}

class CartController extends GetxController {
  var cartItems = <CartItemModel>[].obs;

  void addToCart(Product product) {
    var existing = cartItems.firstWhereOrNull(
      (item) => item.product.id == product.id,
    );
    if (existing != null) {
      existing.quantity++;
    } else {
      cartItems.add(CartItemModel(product: product));
    }
    cartItems.refresh();
  }

  void increaseQuantity(CartItemModel item) {
    item.quantity++;
    cartItems.refresh();
  }

  void decreaseQuantity(CartItemModel item) {
    if (item.quantity > 1) {
      item.quantity--;
    } else {
      cartItems.remove(item);
    }
    cartItems.refresh();
  }

  void toggleSelection(CartItemModel item) {
    item.selected = !item.selected;
    cartItems.refresh();
  }

  void removeFromCart(Product item) {
    cartItems.removeWhere((cartItem) => cartItem.product.id == item.id);
    cartItems.refresh();
  }

  double get totalPrice => cartItems
      .where((item) => item.selected)
      .fold(0, (sum, item) => sum + (item.product.price * item.quantity));
}
