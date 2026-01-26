import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shopking/controllers/cart_controller.dart';
import 'package:shopking/controllers/auth_controller.dart';
import 'package:shopking/controllers/product_controller.dart';
import 'package:shopking/controllers/wishlist_controller.dart';
import 'package:shopking/controllers/order_controller.dart';
import 'pages/home_page.dart';
import 'pages/cart_page.dart';
import 'pages/checkout_page.dart';
import 'pages/wishlist_page.dart';
import 'pages/order_history_page.dart';
import 'pages/profile_page.dart';
import 'pages/auth/login_page.dart';
import 'pages/admin/admin_dashboard.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  Get.put(AuthController());
  Get.put(CartController());
  Get.put(ProductController());
  Get.put(WishlistController());
  Get.put(OrderController());
  
  runApp(ShopKingApp());
}

// ============ ROYAL MEDIEVAL THEME ============
class RoyalTheme {
  // Royal Color Palette
  static const Color gold = Color(0xFFD4AF37);
  static const Color darkGold = Color(0xFFB8860B);
  static const Color burgundy = Color(0xFF800020);
  static const Color darkBurgundy = Color(0xFF4A0012);
  static const Color royalPurple = Color(0xFF4B0082);
  static const Color navy = Color(0xFF1C1C3C);
  static const Color darkNavy = Color(0xFF0D0D1A);
  static const Color parchment = Color(0xFFF5E6C8);
  static const Color cream = Color(0xFFFFF8E7);
  static const Color bronze = Color(0xFFCD7F32);
  
  static ThemeData get theme => ThemeData(
    primaryColor: burgundy,
    scaffoldBackgroundColor: cream,
    colorScheme: ColorScheme.fromSeed(
      seedColor: burgundy,
      primary: burgundy,
      secondary: gold,
      surface: cream,
      background: parchment,
    ),
    textTheme: GoogleFonts.cinzelTextTheme().copyWith(
      headlineLarge: GoogleFonts.cinzelDecorative(
        color: darkNavy,
        fontWeight: FontWeight.bold,
      ),
      headlineMedium: GoogleFonts.cinzel(
        color: darkNavy,
        fontWeight: FontWeight.bold,
      ),
      titleLarge: GoogleFonts.cinzel(
        color: darkNavy,
        fontWeight: FontWeight.w600,
      ),
      titleMedium: GoogleFonts.lora(
        color: darkNavy,
      ),
      bodyLarge: GoogleFonts.lora(
        color: navy,
      ),
      bodyMedium: GoogleFonts.lora(
        color: navy,
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: darkBurgundy,
      foregroundColor: gold,
      elevation: 4,
      shadowColor: Colors.black54,
      centerTitle: true,
      titleTextStyle: GoogleFonts.cinzelDecorative(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: gold,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: burgundy,
        foregroundColor: gold,
        elevation: 4,
        shadowColor: Colors.black54,
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: gold, width: 1),
        ),
        textStyle: GoogleFonts.cinzel(
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 4,
      shadowColor: Colors.black26,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: gold.withValues(alpha: 0.3), width: 1),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: gold),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: gold.withValues(alpha: 0.5)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: burgundy, width: 2),
      ),
      labelStyle: GoogleFonts.lora(color: navy),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: darkBurgundy,
      selectedItemColor: gold,
      unselectedItemColor: parchment.withValues(alpha: 0.6),
      type: BottomNavigationBarType.fixed,
      selectedLabelStyle: GoogleFonts.cinzel(fontSize: 11, fontWeight: FontWeight.bold),
      unselectedLabelStyle: GoogleFonts.cinzel(fontSize: 10),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: parchment,
      selectedColor: burgundy,
      labelStyle: GoogleFonts.lora(color: navy),
      secondaryLabelStyle: GoogleFonts.lora(color: gold),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: gold,
      foregroundColor: darkBurgundy,
      elevation: 6,
    ),
    iconTheme: IconThemeData(
      color: burgundy,
    ),
    dividerTheme: DividerThemeData(
      color: gold.withValues(alpha: 0.3),
      thickness: 1,
    ),
  );
}

class ShopKingApp extends StatelessWidget {
  const ShopKingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ShopKing - Royal Marketplace',
      theme: RoyalTheme.theme,
      initialRoute: '/',
      getPages: [
        GetPage(name: '/', page: () => MainPage()),
        GetPage(name: '/login', page: () => LoginPage()),
        GetPage(name: '/wishlist', page: () => WishlistPage()),
        GetPage(name: '/orders', page: () => OrderHistoryPage()),
        GetPage(name: '/admin', page: () => AdminDashboard()),
      ],
    );
  }
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    final authController = Get.find<AuthController>();
    if (authController.isLoggedIn.value) {
      Get.find<WishlistController>().fetchWishlist();
    }
  }

  List<Widget> get customerPages => [
    HomePage(),
    CartPage(),
    CheckoutPage(),
    ProfilePage(),
  ];

  List<Widget> get adminPages => [
    HomePage(),
    AdminDashboard(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final authController = Get.find<AuthController>();
      final isAdmin = authController.isAdmin.value;
      final pages = isAdmin ? adminPages : customerPages;
      
      if (_currentIndex >= pages.length) {
        _currentIndex = 0;
      }

      return Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: pages,
        ),
        bottomNavigationBar: _buildBottomNav(isAdmin),
      );
    });
  }

  Widget _buildBottomNav(bool isAdmin) {
    if (isAdmin) {
      return Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, -2)),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          items: [
            BottomNavigationBarItem(
              icon: Icon(Icons.store_mall_directory),
              activeIcon: _buildActiveIcon(Icons.store_mall_directory),
              label: 'Treasury',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.admin_panel_settings),
              activeIcon: _buildActiveIcon(Icons.admin_panel_settings),
              label: 'Kingdom',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.account_circle),
              activeIcon: _buildActiveIcon(Icons.account_circle),
              label: 'Throne',
            ),
          ],
        ),
      );
    } else {
      final cartCount = Get.find<CartController>().cartItems.length;
      
      return Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, -2)),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          items: [
            BottomNavigationBarItem(
              icon: Icon(Icons.store_mall_directory),
              activeIcon: _buildActiveIcon(Icons.store_mall_directory),
              label: 'Market',
            ),
            BottomNavigationBarItem(
              icon: Stack(
                children: [
                  Icon(Icons.shopping_basket),
                  if (cartCount > 0)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        padding: EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: RoyalTheme.gold,
                          shape: BoxShape.circle,
                          border: Border.all(color: RoyalTheme.darkBurgundy, width: 1),
                        ),
                        child: Text(
                          '$cartCount',
                          style: TextStyle(color: RoyalTheme.darkBurgundy, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                ],
              ),
              activeIcon: _buildActiveIcon(Icons.shopping_basket),
              label: 'Cart',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.monetization_on),
              activeIcon: _buildActiveIcon(Icons.monetization_on),
              label: 'Pay',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.account_circle),
              activeIcon: _buildActiveIcon(Icons.account_circle),
              label: 'Noble',
            ),
          ],
        ),
      );
    }
  }

  Widget _buildActiveIcon(IconData icon) {
    return Container(
      padding: EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: RoyalTheme.gold.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: RoyalTheme.gold, width: 1),
      ),
      child: Icon(icon, color: RoyalTheme.gold),
    );
  }
}
