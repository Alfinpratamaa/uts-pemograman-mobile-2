import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/product_controller.dart';
import '../widgets/product_card.dart';
import '../main.dart';

class HomePage extends StatelessWidget {
  final ProductController controller = Get.find<ProductController>();

  HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Royal App Bar
          SliverAppBar(
            expandedHeight: 180,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.local_florist, color: RoyalTheme.gold, size: 24),
                  SizedBox(width: 8),
                  Text(
                    'ShopKing',
                    style: GoogleFonts.cinzelDecorative(
                      color: RoyalTheme.gold,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(Icons.local_florist, color: RoyalTheme.gold, size: 24),
                ],
              ),
              centerTitle: true,
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [RoyalTheme.darkNavy, RoyalTheme.darkBurgundy],
                  ),
                ),
                child: Stack(
                  children: [
                    // Decorative pattern
                    Positioned.fill(
                      child: Opacity(
                        opacity: 0.1,
                        child: Image.network(
                          'https://www.transparenttextures.com/patterns/diamond-upholstery.png',
                          repeat: ImageRepeat.repeat,
                          errorBuilder: (_, __, ___) => SizedBox(),
                        ),
                      ),
                    ),
                    // Royal banner
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(height: 30),
                          Container(
                            padding: EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: RoyalTheme.gold, width: 3),
                              color: RoyalTheme.burgundy.withValues(alpha: 0.5),
                            ),
                            child: Icon(Icons.castle, size: 40, color: RoyalTheme.gold),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Search Bar
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: RoyalTheme.gold.withValues(alpha: 0.5)),
                  boxShadow: [
                    BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 2)),
                  ],
                ),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search the Royal Treasury...',
                    hintStyle: GoogleFonts.lora(color: Colors.grey),
                    prefixIcon: Icon(Icons.search, color: RoyalTheme.burgundy),
                    suffixIcon: Icon(Icons.tune, color: RoyalTheme.gold),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 16),
                  ),
                  onChanged: (value) => controller.search(value),
                ),
              ),
            ),
          ),

          // Category Filter
          SliverToBoxAdapter(
            child: SizedBox(
              height: 50,
              child: Obx(() {
                return ListView(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    _buildCategoryChip('All', null, controller),
                    ...controller.categories.map((cat) => 
                      _buildCategoryChip(cat['name'], cat['id'], controller)
                    ),
                  ],
                );
              }),
            ),
          ),

          // Section Title
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  Icon(Icons.auto_awesome, color: RoyalTheme.gold, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Royal Collection',
                    style: GoogleFonts.cinzel(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: RoyalTheme.darkBurgundy,
                    ),
                  ),
                  Spacer(),
                  Obx(() => Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: RoyalTheme.parchment,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: RoyalTheme.gold),
                    ),
                    child: DropdownButton<String>(
                      value: controller.sortOrder.value,
                      underline: SizedBox(),
                      isDense: true,
                      style: GoogleFonts.lora(fontSize: 12, color: RoyalTheme.navy),
                      items: ['Default', 'Harga ↑', 'Harga ↓', 'Nama A-Z', 'Nama Z-A']
                          .map((sort) => DropdownMenuItem(value: sort, child: Text(sort)))
                          .toList(),
                      onChanged: (value) => controller.sortOrder.value = value!,
                    ),
                  )),
                ],
              ),
            ),
          ),

          // Products Grid
          Obx(() {
            if (controller.isLoading.value) {
              return SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(color: RoyalTheme.burgundy),
                      SizedBox(height: 16),
                      Text('Loading treasures...', style: GoogleFonts.lora(color: RoyalTheme.navy)),
                    ],
                  ),
                ),
              );
            }

            final products = controller.sortedProducts;

            if (products.isEmpty) {
              return SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.inventory_2_outlined, size: 80, color: RoyalTheme.gold),
                      SizedBox(height: 16),
                      Text(
                        'No treasures found',
                        style: GoogleFonts.cinzel(color: RoyalTheme.navy, fontSize: 18),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'The royal vault is empty',
                        style: GoogleFonts.lora(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              );
            }

            return SliverPadding(
              padding: EdgeInsets.all(12),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.65,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) => ProductCard(product: products[index]),
                  childCount: products.length,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String label, int? categoryId, ProductController controller) {
    return Obx(() {
      final isSelected = controller.selectedCategoryId.value == categoryId;
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: GestureDetector(
          onTap: () => controller.filterByCategory(categoryId),
          child: AnimatedContainer(
            duration: Duration(milliseconds: 200),
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected ? RoyalTheme.burgundy : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected ? RoyalTheme.gold : RoyalTheme.gold.withValues(alpha: 0.5),
                width: isSelected ? 2 : 1,
              ),
              boxShadow: isSelected ? [
                BoxShadow(color: RoyalTheme.burgundy.withValues(alpha: 0.3), blurRadius: 8),
              ] : null,
            ),
            child: Text(
              label,
              style: GoogleFonts.cinzel(
                color: isSelected ? RoyalTheme.gold : RoyalTheme.navy,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 12,
              ),
            ),
          ),
        ),
      );
    });
  }
}
