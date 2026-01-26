import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/order_controller.dart';
import '../main.dart';

class OrderHistoryPage extends StatelessWidget {
  final OrderController orderController = Get.find<OrderController>();

  OrderHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    orderController.fetchOrders();
    
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.receipt_long, color: RoyalTheme.gold),
            SizedBox(width: 8),
            Text('Royal Decrees'),
          ],
        ),
      ),
      body: Obx(() {
        if (orderController.isLoading.value) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(color: RoyalTheme.burgundy),
                SizedBox(height: 16),
                Text('Loading your decrees...', style: GoogleFonts.lora()),
              ],
            ),
          );
        }

        if (orderController.orders.isEmpty) {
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
                  'No Royal Decrees Yet',
                  style: GoogleFonts.cinzel(fontSize: 20, fontWeight: FontWeight.bold, color: RoyalTheme.darkNavy),
                ),
                SizedBox(height: 8),
                Text(
                  'Start shopping to create orders',
                  style: GoogleFonts.lora(color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: EdgeInsets.all(16),
          itemCount: orderController.orders.length,
          itemBuilder: (context, index) {
            final order = orderController.orders[index];
            return _buildOrderCard(order);
          },
        );
      }),
    );
  }

  Widget _buildOrderCard(Map<String, dynamic> order) {
    final items = order['items'] as List? ?? [];
    final status = order['status'] ?? 'pending';
    final paymentStatus = order['payment_status'] ?? 'unpaid';
    
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: RoyalTheme.gold.withValues(alpha: 0.3)),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8)],
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: RoyalTheme.parchment,
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              border: Border(bottom: BorderSide(color: RoyalTheme.gold.withValues(alpha: 0.3))),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.receipt, size: 16, color: RoyalTheme.burgundy),
                        SizedBox(width: 4),
                        Text(
                          'Decree #${order['id']}',
                          style: GoogleFonts.cinzel(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    SizedBox(height: 4),
                    Text(
                      order['created_at'] ?? '',
                      style: GoogleFonts.lora(color: Colors.grey, fontSize: 11),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _buildStatusBadge(status),
                    SizedBox(height: 4),
                    _buildPaymentBadge(paymentStatus),
                  ],
                ),
              ],
            ),
          ),

          // Items
          Padding(
            padding: EdgeInsets.all(12),
            child: Column(
              children: [
                ...items.take(2).map((item) => Padding(
                  padding: EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          item['image_url'] ?? '',
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 50,
                            height: 50,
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
                              item['title'] ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.cinzel(fontSize: 12),
                            ),
                            Text(
                              '\$${item['price']} × ${item['quantity']}',
                              style: GoogleFonts.lora(color: Colors.grey, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )),
                if (items.length > 2)
                  Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: Text(
                      '+${items.length - 2} more treasures',
                      style: GoogleFonts.lora(color: Colors.grey, fontSize: 11),
                    ),
                  ),
              ],
            ),
          ),

          // Footer
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: RoyalTheme.burgundy.withValues(alpha: 0.05),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total', style: GoogleFonts.cinzel()),
                Row(
                  children: [
                    Icon(Icons.monetization_on, color: RoyalTheme.gold, size: 18),
                    SizedBox(width: 4),
                    Text(
                      '\$${(order['total_amount'] ?? 0).toStringAsFixed(2)}',
                      style: GoogleFonts.cinzelDecorative(
                        fontSize: 18,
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
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bgColor;
    Color textColor;
    IconData icon;
    
    switch (status.toLowerCase()) {
      case 'completed':
        bgColor = Colors.green.shade100;
        textColor = Colors.green.shade800;
        icon = Icons.check_circle;
        break;
      case 'processing':
        bgColor = Colors.blue.shade100;
        textColor = Colors.blue.shade800;
        icon = Icons.sync;
        break;
      case 'shipped':
        bgColor = Colors.purple.shade100;
        textColor = Colors.purple.shade800;
        icon = Icons.local_shipping;
        break;
      case 'cancelled':
        bgColor = Colors.red.shade100;
        textColor = Colors.red.shade800;
        icon = Icons.cancel;
        break;
      default:
        bgColor = Colors.orange.shade100;
        textColor = Colors.orange.shade800;
        icon = Icons.pending;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: textColor),
          SizedBox(width: 4),
          Text(
            status.toUpperCase(),
            style: GoogleFonts.cinzel(fontSize: 9, color: textColor, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentBadge(String status) {
    final isPaid = status == 'paid';
    
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isPaid ? RoyalTheme.gold.withValues(alpha: 0.2) : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isPaid ? RoyalTheme.gold : Colors.grey),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isPaid ? Icons.monetization_on : Icons.money_off,
            size: 12,
            color: isPaid ? RoyalTheme.darkGold : Colors.grey,
          ),
          SizedBox(width: 4),
          Text(
            status.toUpperCase(),
            style: GoogleFonts.cinzel(
              fontSize: 9,
              color: isPaid ? RoyalTheme.darkGold : Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
