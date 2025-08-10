// lib/data/models/order.dart
import 'cart_item.dart';

class Order {
  final String id;
  final List<CartItem> items;
  final double total;
  final DateTime date;
  final String status;
  final String? shippingAddress;

  Order({
    required this.id,
    required this.items,
    required this.total,
    required this.date,
    required this.status,
    this.shippingAddress,
  });

  int get totalItems {
    return items.fold(0, (sum, item) => sum + item.quantity);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'items': items.map((item) => item.toJson()).toList(),
      'total': total,
      'date': date.toIso8601String(),
      'status': status,
      'shippingAddress': shippingAddress,
    };
  }

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'],
      items: (json['items'] as List)
          .map((item) => CartItem.fromJson(item))
          .toList(),
      total: json['total'].toDouble(),
      date: DateTime.parse(json['date']),
      status: json['status'],
      shippingAddress: json['shippingAddress'],
    );
  }
}