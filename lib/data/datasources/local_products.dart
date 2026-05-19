import 'package:flutter/material.dart';
import '../../domain/entities/product.dart';

class LocalProducts {
  static const List<Product> products = [
    Product(
      id: 'set-playa-blanco',
      name: 'Set playa blanco',
      category: 'Sets',
      price: 129000,
      description:
          'Set que incluye vestido de baño y pareo, ideal para días soleados en la playa.',
      sizes: ['XS', 'S', 'M', 'L'],
      colors: [
        Colors.white,
        Colors.black,
      ],
      imagePath: 'assets/images/products/setplaya.jpeg',
    ),
    Product(
      id: 'enterizo-negro',
      name: 'Enterizo negro',
      category: 'Enterizos',
      price: 169000,
      description:
          'Enterizo negro elegante, perfecto para eventos de noche. Ajuste favorecedor y caída fluida.',
      sizes: ['S', 'M', 'L', 'XL'],
      colors: [
        Colors.black,
      ],
      imagePath: 'assets/images/products/enterizo_negro.jpeg',
    ),
    Product(
      id: 'set-negro',
      name: 'Set negro',
      category: 'Sets',
      price: 149000,
      description:
          'Set negro corto, ideal para ocasiones especiales',
      sizes: ['XS', 'S', 'M', 'L'],
      colors: [
        Colors.black,
        Colors.white,
      ],
      imagePath: 'assets/images/products/setnegro.jpeg',
    ),
    Product(
      id: 'vestido-blanco',
      name: 'Vestido blanco',
      category: 'Vestidos cortos',
      price: 139900,
      description:
          'Vestido corto, ideal para cualquier outfit y brinda versatilidad',
      sizes: ['S', 'M', 'L'],
      colors: [
        Colors.white,
        Colors.redAccent,
      ],
      imagePath: 'assets/images/products/vestido_blanco.jpeg',
    ),
  ];
}
