import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../controllers/cart_controller.dart';
import '../controllers/auth_controller.dart';
import '../services/api_service.dart';
import '../main.dart';

class CheckoutPage extends StatelessWidget {
  final CartController cartController = Get.find<CartController>();
  final addressController = TextEditingController();

  CheckoutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.monetization_on, color: RoyalTheme.gold),
            SizedBox(width: 8),
            Text('Royal Payment'),
          ],
        ),
      ),
      body: Obx(() {
        var selectedItems = cartController.cartItems
            .where((item) => item.selected)
            .toList();
        if (selectedItems.isEmpty) {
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
                  child: Icon(Icons.receipt_long, size: 60, color: RoyalTheme.burgundy),
                ),
                SizedBox(height: 24),
                Text(
                  'No Items Selected',
                  style: GoogleFonts.cinzel(fontSize: 20, color: RoyalTheme.darkNavy, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Text(
                  'Select treasures in your cart first',
                  style: GoogleFonts.lora(color: Colors.grey),
                ),
              ],
            ),
          );
        }
        return Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.all(16),
                children: [
                  // Royal Shipping Banner
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [RoyalTheme.darkBurgundy, RoyalTheme.burgundy],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: RoyalTheme.gold, width: 1),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.local_shipping, color: RoyalTheme.gold, size: 32),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Royal Delivery',
                                style: GoogleFonts.cinzel(color: RoyalTheme.gold, fontWeight: FontWeight.bold),
                              ),
                              Text(
                                'Your treasures delivered with royal care',
                                style: GoogleFonts.lora(color: RoyalTheme.parchment, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20),

                  // Shipping Address
                  Text(
                    '⚜ Delivery Castle ⚜',
                    style: GoogleFonts.cinzel(fontSize: 16, fontWeight: FontWeight.bold, color: RoyalTheme.darkNavy),
                  ),
                  SizedBox(height: 8),
                  TextField(
                    controller: addressController,
                    maxLines: 3,
                    style: GoogleFonts.lora(),
                    decoration: InputDecoration(
                      hintText: 'Enter your castle address...',
                      hintStyle: GoogleFonts.lora(color: Colors.grey),
                      prefixIcon: Padding(
                        padding: EdgeInsets.only(left: 12, right: 8),
                        child: Icon(Icons.castle, color: RoyalTheme.burgundy),
                      ),
                    ),
                  ),
                  SizedBox(height: 24),
                  
                  // Items
                  Row(
                    children: [
                      Icon(Icons.inventory_2, color: RoyalTheme.gold, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Royal Treasures (${selectedItems.length})',
                        style: GoogleFonts.cinzel(fontSize: 16, fontWeight: FontWeight.bold, color: RoyalTheme.darkNavy),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  ...selectedItems.map((item) => Container(
                    margin: EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: RoyalTheme.gold.withValues(alpha: 0.3)),
                      boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
                    ),
                    child: ListTile(
                      contentPadding: EdgeInsets.all(8),
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          item.product.image,
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 60,
                            height: 60,
                            color: RoyalTheme.parchment,
                            child: Icon(Icons.image, color: RoyalTheme.gold),
                          ),
                        ),
                      ),
                      title: Text(
                        item.product.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.cinzel(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      subtitle: Text(
                        '\$${item.product.price} × ${item.quantity}',
                        style: GoogleFonts.lora(color: Colors.grey, fontSize: 12),
                      ),
                      trailing: Text(
                        '\$${(item.product.price * item.quantity).toStringAsFixed(2)}',
                        style: GoogleFonts.cinzel(fontWeight: FontWeight.bold, color: RoyalTheme.burgundy),
                      ),
                    ),
                  )),
                ],
              ),
            ),
            
            // Bottom Total & Pay Button
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: RoyalTheme.gold, width: 2)),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -2))],
              ),
              child: SafeArea(
                child: Column(
                  children: [
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: RoyalTheme.parchment,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: RoyalTheme.gold.withValues(alpha: 0.5)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Royal Total', style: GoogleFonts.cinzel(fontSize: 16)),
                          Row(
                            children: [
                              Icon(Icons.monetization_on, color: RoyalTheme.gold),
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
                    SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton.icon(
                        onPressed: () => _processCheckout(context, selectedItems),
                        icon: Icon(Icons.payment, size: 24),
                        label: Text('Pay with Midtrans', style: GoogleFonts.cinzel(fontSize: 16)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: RoyalTheme.gold,
                          foregroundColor: RoyalTheme.darkBurgundy,
                        ),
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

  void _processCheckout(BuildContext context, List<CartItemModel> items) async {
    final authController = Get.find<AuthController>();
    
    if (!authController.isLoggedIn.value) {
      Get.snackbar('Royal Notice', 'Please enter the kingdom first');
      Get.toNamed('/login');
      return;
    }

    if (addressController.text.isEmpty) {
      Get.snackbar('Royal Notice', 'Please enter your castle address');
      return;
    }

    Get.dialog(
      Center(
        child: Container(
          padding: EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: RoyalTheme.gold, width: 2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: RoyalTheme.burgundy),
              SizedBox(height: 16),
              Text('Preparing your order...', style: GoogleFonts.lora()),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );

    try {
      final orderItems = items.map((item) => {
        'product_id': item.product.id,
        'quantity': item.quantity,
      }).toList();

      final orderResult = await ApiService.createOrder(orderItems, addressController.text);
      
      Get.back();

      final paymentUrl = orderResult['payment_url'];
      final orderId = orderResult['id'];

      if (paymentUrl != null) {
        _showPaymentDialog(context, paymentUrl, orderId, items);
      } else {
        Get.snackbar('Error', 'Failed to get payment URL');
      }
    } catch (e) {
      Get.back();
      Get.snackbar('Error', e.toString());
    }
  }

  void _showPaymentDialog(BuildContext context, String paymentUrl, int orderId, List<CartItemModel> items) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: RoyalTheme.gold, width: 2),
        ),
        title: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: RoyalTheme.burgundy,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.payment, color: RoyalTheme.gold),
            ),
            SizedBox(width: 12),
            Text('Royal Payment', style: GoogleFonts.cinzel()),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Order #$orderId has been created.',
              style: GoogleFonts.lora(),
            ),
            SizedBox(height: 16),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: RoyalTheme.parchment,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: RoyalTheme.gold),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: RoyalTheme.burgundy, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Complete payment in browser, then check Order History.',
                      style: GoogleFonts.lora(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel', style: GoogleFonts.cinzel()),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              final uri = Uri.parse(paymentUrl);
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
                
                cartController.cartItems.removeWhere((item) => item.selected);
                cartController.cartItems.refresh();
                
                Get.back();
                Get.snackbar('Royal Notice', 'Complete payment in browser');
                Get.toNamed('/orders');
              }
            },
            icon: Icon(Icons.open_in_new),
            label: Text('Open Payment', style: GoogleFonts.cinzel()),
          ),
        ],
      ),
    );
  }
}
