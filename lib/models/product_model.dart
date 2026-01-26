class Product {
  final int id;
  final String title;
  final String image;
  final double price;
  final String description;
  final String category;
  final int? categoryId;
  final int? stock;

  Product({
    required this.id,
    required this.title,
    required this.image,
    required this.price,
    required this.description,
    required this.category,
    this.categoryId,
    this.stock,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      title: json['title'] ?? '',
      image: json['image_url'] ?? json['image'] ?? '',
      price: (json['price'] as num).toDouble(),
      description: json['description'] ?? '',
      category: json['category_name'] ?? json['category'] ?? '',
      categoryId: json['category_id'],
      stock: json['stock'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'image_url': image,
      'price': price,
      'description': description,
      'category_id': categoryId,
      'stock': stock,
    };
  }
}
