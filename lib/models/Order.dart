import 'orderitem.dart';

class Order {
  final String id;
  final String customerId;
  final DateTime createdAt;
  final double totalPrice;
  final List<OrderItem> items;

  Order({
    required this.id,
    required this.customerId,
    required this.createdAt,
    required this.totalPrice,
    required this.items,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    var itemsJson = json['items'] as List<dynamic>? ?? [];
    List<OrderItem> itemsList =
        itemsJson.map((i) => OrderItem.fromJson(i)).toList();

    return Order(
      id: json['id'],
      customerId: json['customerId'],
      createdAt: DateTime.parse(json['createdAt']),
      totalPrice: (json['totalPrice'] as num).toDouble(),
      items: itemsList,
    );
  }
}