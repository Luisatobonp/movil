import 'package:flutter/material.dart';
import '../cart/cart_controller.dart';

class OrderItemSnapshot {
  final String productName;
  final String category;
  final int unitPrice;
  final int quantity;
  final String size;
  final Color color;

  OrderItemSnapshot({
    required this.productName,
    required this.category,
    required this.unitPrice,
    required this.quantity,
    required this.size,
    required this.color,
  });

  int get total => unitPrice * quantity;
}

class Order {
  final String id;
  final DateTime date;
  final String status; // Ej: 'Confirmado', 'En camino', 'Entregado'
  final int total;
  final List<OrderItemSnapshot> items;
  final ShippingInfo shipping;

  Order({
    required this.id,
    required this.date,
    required this.status,
    required this.total,
    required this.items,
    required this.shipping,
  });
}

class OrdersController {
  OrdersController._();
  static final OrdersController instance = OrdersController._();

  final ValueNotifier<List<Order>> ordersNotifier =
      ValueNotifier<List<Order>>([]);

  List<Order> get orders => List.unmodifiable(ordersNotifier.value);

  void addOrder(Order order) {
    final current = List<Order>.from(ordersNotifier.value);
    // Insertamos al inicio para que el más reciente quede arriba
    current.insert(0, order);
    ordersNotifier.value = current;
  }

  void clear() {
    ordersNotifier.value = [];
  }

  void updateStatus(String orderId, String newStatus) {
    final current = List<Order>.from(ordersNotifier.value);
    final index = current.indexWhere((o) => o.id == orderId);
    if (index >= 0) {
      final order = current[index];
      current[index] = Order(
        id: order.id,
        date: order.date,
        status: newStatus,
        total: order.total,
        items: order.items,
        shipping: order.shipping,
      );
      ordersNotifier.value = current;
    }
  }
}
