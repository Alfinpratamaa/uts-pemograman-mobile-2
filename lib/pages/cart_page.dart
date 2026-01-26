import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/cart_controller.dart';
import '../main.dart';

class CartPage extends StatelessWidget {
  CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cartController = Get.find<CartController>();
    
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.shopping_basket, color: RoyalTheme.gold),
            SizedBox(width: 8),
            Text('Royal Cart'),
          ],
        ),
        actions: [
          Obx(() {
            if (cartController.cartItems.isEmpty) return SizedBox();
            return TextButton.icon(
              onPressed: () {
                Get.dialog(
                  AlertDialog(
                    title: Row(
                      children: [
                        Icon(Icons.warning_amber, color: RoyalTheme.gold),
                        SizedBox(width: 8),
                        Text('Clear Cart', style: GoogleFonts.cinzel()),
                      ],
                    ),
                    content: Text('Remove all items from royal cart?', style: GoogleFonts.lora()),
                    actions: [
                      TextButton(onPressed: () => Get.back(), child: Text('Cancel')),
                      ElevatedButton(
                        onPressed: () {
                          cartController.clearCart();
                          Get.back();
                        },
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                        child: Text('Clear All'),
                      ),
                    ],
                  ),
                );
              },
              icon: Icon(Icons.delete_sweep, color: RoyalTheme.parchment),
              label: Text('Clear', style: TextStyle(color: RoyalTheme.parchment)),
            );
          }),
        ],
      ),
      body: Obx(() {
        if (cartController.cartItems.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: RoyalTheme.parchment,
                    border: Border.all(color: RoyalTheme.gold.withValues(alpha: 0.5), width: 2),
                  ),
                  child: Icon(Icons.shopping_basket_outlined, size: 60, color: RoyalTheme.burgundy),
                ),
                SizedBox(height: 24),
                Text(
                  'Your Royal Cart is Empty',
                  style: GoogleFonts.cinzel(fontSize: 20, color: RoyalTheme.darkNavy, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Text(
                  'Browse the treasury and add treasures',
                  style: GoogleFonts.lora(color: Colors.grey),
                ),
              ],
            ),
          );
        }
        
        return Column(
          children: [
            // Select All
            Container(
              color: RoyalTheme.parchment,
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Checkbox(
                    value: cartController.cartItems.every((item) => item.selected),
                    onChanged: (val) => cartController.selectAll(val ?? false),
                    activeColor: RoyalTheme.burgundy,
                  ),
                  Text('Select All Treasures', style: GoogleFonts.cinzel(fontWeight: FontWeight.bold)),
                  Spacer(),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: RoyalTheme.burgundy,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: RoyalTheme.gold),
                    ),
                    child: Text(
                      '${cartController.cartItems.length} items',
                      style: GoogleFonts.cinzel(color: RoyalTheme.gold, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: RoyalTheme.gold.withValues(alpha: 0.3)),

            // Cart Items
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.all(12),
                itemCount: cartController.cartItems.length,
                itemBuilder: (context, index) {
                  var item = cartController.cartItems[index];
                  return Container(
                    margin: EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: RoyalTheme.gold.withValues(alpha: 0.3)),
                      boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)],
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Checkbox(
                            value: item.selected,
                            onChanged: (val) => cartController.toggleSelect(item),
                            activeColor: RoyalTheme.burgundy,
                          ),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              item.product.image,
                              width: 70,
                              height: 70,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                width: 70,
                                height: 70,
                                color: RoyalTheme.parchment,
                                child: Icon(Icons.image, color: RoyalTheme.gold),
                              ),
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.product.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.cinzel(fontWeight: FontWeight.bold, fontSize: 13),
                                ),
                                SizedBox(height: 4),
                                Row(
                                  children: [
                                    Icon(Icons.monetization_on, size: 14, color: RoyalTheme.gold),
                                    SizedBox(width: 4),
                                    Text(
                                      '\$${item.product.price}',
                                      style: GoogleFonts.cinzel(
                                        color: RoyalTheme.burgundy,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 8),
                                Row(
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        color: RoyalTheme.parchment,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: RoyalTheme.gold.withValues(alpha: 0.5)),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            icon: Icon(Icons.remove, color: RoyalTheme.burgundy, size: 18),
                                            onPressed: () => cartController.decreaseQuantity(item),
                                            constraints: BoxConstraints(minWidth: 32, minHeight: 32),
                                            padding: EdgeInsets.zero,
                                          ),
                                          Container(
                                            padding: EdgeInsets.symmetric(horizontal: 12),
                                            child: Text(
                                              '${item.quantity}',
                                              style: GoogleFonts.cinzel(fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                          IconButton(
                                            icon: Icon(Icons.add, color: RoyalTheme.burgundy, size: 18),
                                            onPressed: () => cartController.increaseQuantity(item),
                                            constraints: BoxConstraints(minWidth: 32, minHeight: 32),
                                            padding: EdgeInsets.zero,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Spacer(),
                                    IconButton(
                                      icon: Icon(Icons.delete_outline, color: Colors.red),
                                      onPressed: () => cartController.removeItem(item),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // Bottom Total
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: RoyalTheme.gold, width: 2)),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -2))],
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Royal Total', style: GoogleFonts.cinzel(color: Colors.grey, fontSize: 12)),
                          SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(Icons.monetization_on, color: RoyalTheme.gold, size: 24),
                              SizedBox(width: 4),
                              Text(
                                '\$${cartController.totalPrice.toStringAsFixed(2)}',
                                style: GoogleFonts.cinzelDecorative(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: RoyalTheme.burgundy,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
