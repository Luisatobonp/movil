import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; // 👈 NUEVO
import '../../../domain/entities/product.dart';
import 'dart:convert';


class CartItem {
  final Product product;
  final String size;
  final Color color;
  int quantity;

  CartItem({
    required this.product,
    required this.size,
    required this.color,
    required this.quantity,
  });

  int get total => product.price * quantity;
  Map<String, dynamic> toJson() {
  return {
    'product': {
      'id': product.id,
      'name': product.name,
      'category': product.category,
      'price': product.price,
      'description': product.description,
      'sizes': product.sizes,
      'colors': product.colors.map((c) => c.value).toList(),
      'imagePath': product.imagePath,
    },
    'size': size,
    'color': color.value,
    'quantity': quantity,
  };
}

factory CartItem.fromJson(Map<String, dynamic> json) {
  final productJson = json['product'];

  return CartItem(
    product: Product(
      id: productJson['id'],
      name: productJson['name'],
      category: productJson['category'],
      price: productJson['price'],
      description: productJson['description'],
      sizes: List<String>.from(productJson['sizes']),
      colors: List<int>.from(productJson['colors'])
          .map((value) => Color(value))
          .toList(),
      imagePath: productJson['imagePath'],
    ),
    size: json['size'],
    color: Color(json['color']),
    quantity: json['quantity'],
  );
}

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CartItem &&
    other.product.id == product.id &&
    other.size == size &&
    other.color.value == color.value;
  }

  @override
  int get hashCode => Object.hash(product.id, size, color.value);
}

// Información de envío
class ShippingInfo {
  final String fullName;
  final String address;
  final String city;
  final String postalCode;
  final String phone;

  ShippingInfo({
    required this.fullName,
    required this.address,
    required this.city,
    required this.postalCode,
    required this.phone,
  });

  ShippingInfo copyWith({
    String? fullName,
    String? address,
    String? city,
    String? postalCode,
    String? phone,
  }) {
    return ShippingInfo(
      fullName: fullName ?? this.fullName,
      address: address ?? this.address,
      city: city ?? this.city,
      postalCode: postalCode ?? this.postalCode,
      phone: phone ?? this.phone,
    );
  }
}

class CartController {
  CartController._private();
  static final CartController instance = CartController._private();

  static const String _cartStorageKey = 'cart_items';

  /// Lista reactiva de items en el carrito
  final ValueNotifier<List<CartItem>> itemsNotifier =
      ValueNotifier<List<CartItem>>([]);

  /// Info de envío reactiva
  final ValueNotifier<ShippingInfo> shippingNotifier =
      ValueNotifier<ShippingInfo>(
    ShippingInfo(
      fullName: 'Ana Pérez',
      address: 'Calle Falsa 123, Piso 4, Dpto B',
      city: 'Bogotá',
      postalCode: '110111',
      phone: '+57 300 123 4567',
    ),
  );

  List<CartItem> get items => List.unmodifiable(itemsNotifier.value);
  ShippingInfo get shippingInfo => shippingNotifier.value;

  int get total {
    return itemsNotifier.value.fold(0, (sum, item) => sum + item.total);
  }

  int get subtotal => total;

  int get shippingCost => items.isEmpty ? 0 : 10000; // envío demo

  int get grandTotal => subtotal + shippingCost;

  void addItem({
    required Product product,
    required String size,
    required Color color,
    required int quantity,
  }) {
    final items = List<CartItem>.from(itemsNotifier.value);

    // Si ya existe misma prenda + talla + color, solo sumamos cantidad
    final index = items.indexWhere((item) =>
    item.product.id == product.id &&
    item.size == size &&
    item.color.value == color.value);

    if (index >= 0) {
      items[index].quantity += quantity;
    } else {
      items.add(
        CartItem(
          product: product,
          size: size,
          color: color,
          quantity: quantity,
        ),
      );
    }

    itemsNotifier.value = items;
    _saveCart();
  }

  void incrementQuantity(CartItem item) {
    final items = List<CartItem>.from(itemsNotifier.value);
    final index = items.indexOf(item);
    if (index >= 0) {
      items[index].quantity++;
      itemsNotifier.value = items;
      _saveCart();
    }
  }

  void decrementQuantity(CartItem item) {
    final items = List<CartItem>.from(itemsNotifier.value);
    final index = items.indexOf(item);
    if (index >= 0) {
      if (items[index].quantity > 1) {
        items[index].quantity--;
      } else {
        items.removeAt(index);
      }
      itemsNotifier.value = items;
      _saveCart();
    }
  }

  void removeItem(CartItem item) {
    final items = List<CartItem>.from(itemsNotifier.value);
    items.remove(item);
    itemsNotifier.value = items;
    _saveCart();
  }

  void clear() {
  itemsNotifier.value = [];
  _saveCart();
}

  void updateShipping(ShippingInfo info) {
    shippingNotifier.value = info;
  }

  /// 👇 NUEVO: sincroniza nombre y teléfono con el perfil guardado
  Future<void> syncShippingWithProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final userName = prefs.getString('user_name');
    final userPhone = prefs.getString('user_phone');

    final current = shippingNotifier.value;

    shippingNotifier.value = current.copyWith(
      fullName: userName ?? current.fullName,
      phone: userPhone ?? current.phone,
    );
  }
  Future<void> _saveCart() async {
  final prefs = await SharedPreferences.getInstance();

  final data = itemsNotifier.value
      .map((item) => jsonEncode(item.toJson()))
      .toList();

  await prefs.setStringList(_cartStorageKey, data);
}
Future<void> loadCart() async {
  final prefs = await SharedPreferences.getInstance();

  final raw = prefs.getStringList(_cartStorageKey) ?? [];

  final items = raw
      .map((item) => CartItem.fromJson(jsonDecode(item)))
      .toList();

  itemsNotifier.value = items;
}
}


