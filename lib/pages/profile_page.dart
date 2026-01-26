import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/auth_controller.dart';
import '../controllers/wishlist_controller.dart';
import '../controllers/order_controller.dart';
import '../main.dart';

class ProfilePage extends StatelessWidget {
  ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    
    return Scaffold(
      body: Obx(() {
        if (!authController.isLoggedIn.value) {
          return _buildGuestView();
        }
        return _buildProfileView(authController);
      }),
    );
  }

  Widget _buildGuestView() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [RoyalTheme.darkBurgundy, RoyalTheme.cream],
        ),
      ),
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    border: Border.all(color: RoyalTheme.gold, width: 3),
                    boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 15)],
                  ),
                  child: Icon(Icons.shield, size: 60, color: RoyalTheme.burgundy),
                ),
                SizedBox(height: 24),
                Text(
                  'Welcome, Traveler',
                  style: GoogleFonts.cinzelDecorative(
                    fontSize: 24,
                    color: RoyalTheme.gold,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Enter the kingdom to access\nyour royal privileges',
                  style: GoogleFonts.lora(color: RoyalTheme.parchment),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 32),
                ElevatedButton.icon(
                  onPressed: () => Get.toNamed('/login'),
                  icon: Icon(Icons.login),
                  label: Text('Enter Kingdom'),
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileView(AuthController authController) {
    final user = authController.currentUser.value;
    final isAdmin = authController.isAdmin.value;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0.0, 0.35, 0.35, 1.0],
          colors: [
            RoyalTheme.darkNavy,
            RoyalTheme.darkBurgundy,
            RoyalTheme.cream,
            RoyalTheme.cream,
          ],
        ),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Header
              Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  children: [
                    // Avatar
                    Container(
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        border: Border.all(color: RoyalTheme.gold, width: 3),
                        boxShadow: [
                          BoxShadow(color: RoyalTheme.gold.withValues(alpha: 0.5), blurRadius: 15, spreadRadius: 3),
                        ],
                      ),
                      child: Icon(
                        isAdmin ? Icons.auto_awesome : Icons.person,
                        size: 50,
                        color: isAdmin ? RoyalTheme.gold : RoyalTheme.burgundy,
                      ),
                    ),
                    SizedBox(height: 16),
                    Text(
                      user?['full_name'] ?? 'Noble One',
                      style: GoogleFonts.cinzelDecorative(
                        fontSize: 22,
                        color: RoyalTheme.gold,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    if (isAdmin)
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: [RoyalTheme.gold, RoyalTheme.darkGold]),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.verified, size: 14, color: RoyalTheme.darkBurgundy),
                            SizedBox(width: 4),
                            Text(
                              'KINGDOM RULER',
                              style: GoogleFonts.cinzel(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: RoyalTheme.darkBurgundy,
                              ),
                            ),
                          ],
                        ),
                      ),
                    SizedBox(height: 8),
                    Text(
                      user?['email'] ?? '',
                      style: GoogleFonts.lora(color: RoyalTheme.parchment.withValues(alpha: 0.8), fontSize: 13),
                    ),
                  ],
                ),
              ),

              // Menu Items
              Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  children: [
                    if (!isAdmin) ...[
                      _buildMenuItem(
                        icon: Icons.favorite,
                        title: 'Royal Favorites',
                        subtitle: 'Your treasured items',
                        onTap: () {
                          Get.find<WishlistController>().fetchWishlist();
                          Get.toNamed('/wishlist');
                        },
                      ),
                      SizedBox(height: 12),
                      _buildMenuItem(
                        icon: Icons.receipt_long,
                        title: 'Royal Decrees',
                        subtitle: 'Your order history',
                        onTap: () {
                          Get.find<OrderController>().fetchOrders();
                          Get.toNamed('/orders');
                        },
                      ),
                      SizedBox(height: 12),
                    ],
                    if (isAdmin) ...[
                      _buildMenuItem(
                        icon: Icons.admin_panel_settings,
                        title: 'Kingdom Management',
                        subtitle: 'Manage products & orders',
                        onTap: () => Get.toNamed('/admin'),
                      ),
                      SizedBox(height: 12),
                    ],
                    _buildMenuItem(
                      icon: Icons.logout,
                      title: 'Leave Kingdom',
                      subtitle: 'Sign out from your account',
                      isDestructive: true,
                      onTap: () async {
                        await Get.find<AuthController>().logout();
                        Get.offAllNamed('/');
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDestructive ? Colors.red.shade200 : RoyalTheme.gold.withValues(alpha: 0.3),
        ),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Container(
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isDestructive 
                ? Colors.red.shade50 
                : RoyalTheme.burgundy.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDestructive ? Colors.red.shade200 : RoyalTheme.gold.withValues(alpha: 0.5),
            ),
          ),
          child: Icon(
            icon,
            color: isDestructive ? Colors.red : RoyalTheme.burgundy,
          ),
        ),
        title: Text(
          title,
          style: GoogleFonts.cinzel(
            fontWeight: FontWeight.bold,
            color: isDestructive ? Colors.red : RoyalTheme.darkNavy,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: GoogleFonts.lora(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
        trailing: Icon(
          Icons.chevron_right,
          color: isDestructive ? Colors.red : RoyalTheme.gold,
        ),
        onTap: onTap,
      ),
    );
  }
}
