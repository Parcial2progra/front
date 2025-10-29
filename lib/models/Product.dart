class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final int stock;
  final String companyId;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.stock,
    required this.companyId,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['name'],
      description: json['description'] ?? '',
      price: (json['price'] as num).toDouble(),
      stock: json['stock'],
      companyId: json['companyId'],
    );
  }
}
