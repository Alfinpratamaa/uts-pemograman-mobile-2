import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/product_controller.dart';
import '../widgets/product_card.dart';

class HomePage extends StatelessWidget {
  final ProductController controller = Get.put(ProductController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('ShopKing')),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(color: Colors.grey.shade300, blurRadius: 6),
                ],
              ),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Cari produk...',
                  prefixIcon: Icon(Icons.search, color: Colors.deepPurple),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 14),
                ),
                onChanged: (value) => controller.searchQuery.value = value,
              ),
            ),
          ),

          // Filter Chips
          Obx(() {
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: controller.categories.map((cat) {
                  bool isSelected = controller.selectedCategory.value == cat;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(cat),
                      selected: isSelected,
                      onSelected: (_) =>
                          controller.selectedCategory.value = cat,
                      selectedColor: Colors.deepPurple,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.black,
                      ),
                    ),
                  );
                }).toList(),
              ),
            );
          }),

          // Sort Dropdown
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8),
            child: Obx(() {
              return Container(
                padding: EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(color: Colors.grey.shade300, blurRadius: 6),
                  ],
                ),
                child: DropdownButton<String>(
                  value: controller.sortOrder.value,
                  underline: SizedBox(),
                  items:
                      ['Default', 'Harga ↑', 'Harga ↓', 'Nama A-Z', 'Nama Z-A']
                          .map(
                            (sort) => DropdownMenuItem(
                              value: sort,
                              child: Text(sort),
                            ),
                          )
                          .toList(),
                  onChanged: (value) => controller.sortOrder.value = value!,
                ),
              );
            }),
          ),

          // Produk Grid
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return Center(child: CircularProgressIndicator());
              }

              var filteredProducts = controller.products.where((product) {
                bool categoryMatch =
                    controller.selectedCategory.value == 'All' ||
                    product.category == controller.selectedCategory.value;

                bool searchMatch = product.title.toLowerCase().contains(
                  controller.searchQuery.value.toLowerCase(),
                );

                return categoryMatch && searchMatch;
              }).toList();

              // Sorting
              if (controller.sortOrder.value == 'Harga ↑') {
                filteredProducts.sort((a, b) => a.price.compareTo(b.price));
              } else if (controller.sortOrder.value == 'Harga ↓') {
                filteredProducts.sort((a, b) => b.price.compareTo(a.price));
              } else if (controller.sortOrder.value == 'Nama A-Z') {
                filteredProducts.sort((a, b) => a.title.compareTo(b.title));
              } else if (controller.sortOrder.value == 'Nama Z-A') {
                filteredProducts.sort((a, b) => b.title.compareTo(a.title));
              }

              return GridView.builder(
                padding: EdgeInsets.all(12),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.7,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: filteredProducts.length,
                itemBuilder: (context, index) {
                  return ProductCard(product: filteredProducts[index]);
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}
