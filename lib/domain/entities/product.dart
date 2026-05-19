import 'package:flutter/material.dart';

class Product {
  final String id;
  final String name;
  final String category;
  final int price;
  final String description;
  final List<String> sizes;
  final List<Color> colors;
  final String imagePath;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.description,
    required this.sizes,
    required this.colors,
    required this.imagePath,
  });
}
