import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
class FavoriteItem {
  final String id;
  final String name;
  final String category;
  final int price;
  final String description;
  final List<String> sizes;
  final List<Color> colors;
  final String imagePath;

    FavoriteItem({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.description,
    required this.sizes,
    required this.colors,
    required this.imagePath,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'price': price,
      'description': description,
      'sizes': sizes,
      'colors': colors.map((color) => color.value).toList(),
      'imagePath': imagePath,
    };
  }

  factory FavoriteItem.fromJson(Map<String, dynamic> json) {
    return FavoriteItem(
      id: json['id'],
      name: json['name'],
      category: json['category'],
      price: json['price'],
      description: json['description'],
      sizes: List<String>.from(json['sizes']),
      colors: List<int>.from(json['colors'])
          .map((value) => Color(value))
          .toList(),
      imagePath: json['imagePath'],
    );
  }
}

class FavoritesController {
  FavoritesController._();
  static final FavoritesController instance = FavoritesController._();

  static const String _storageKey = 'favorite_items';

  final ValueNotifier<List<FavoriteItem>> favoritesNotifier =
      ValueNotifier<List<FavoriteItem>>([]);

  List<FavoriteItem> get favorites =>
      List.unmodifiable(favoritesNotifier.value);

  bool isFavorite(String id) {
    return favoritesNotifier.value.any((item) => item.id == id);
  }

  void addFavorite({
    required String id,
    required String name,
    required String category,
    required int price,
    required String description,
    required List<String> sizes,
    required List<Color> colors,
    required String imagePath,
  }) {
    final current = List<FavoriteItem>.from(favoritesNotifier.value);

    if (current.any((item) => item.id == id)) return;

    current.add(
      FavoriteItem(
        id: id,
        name: name,
        category: category,
        price: price,
        description: description,
        sizes: sizes,
        colors: colors,
        imagePath: imagePath,
      ),
    );

    favoritesNotifier.value = current;
    _saveFavorites();
    
  }

  void removeFavoriteById(String id) {
    final current = List<FavoriteItem>.from(favoritesNotifier.value);

    current.removeWhere((item) => item.id == id);
    favoritesNotifier.value = current;
    _saveFavorites();
  }

  void toggleFavorite({
    required String id,
    required String name,
    required String category,
    required int price,
    required String description,
    required List<String> sizes,
    required List<Color> colors,
    required String imagePath,
  }) {
    if (isFavorite(id)) {
      removeFavoriteById(id);
    } else {
      addFavorite(
        id: id,
        name: name,
        category: category,
        price: price,
        description: description,
        sizes: sizes,
        colors: colors,
        imagePath: imagePath,
      );
    }
  }

    void setFavorite({
    required bool isFavoriteFlag,
    required String id,
    required String name,
    required String category,
    required int price,
    required String description,
    required List<String> sizes,
    required List<Color> colors,
    required String imagePath,
  }) {
    if (isFavoriteFlag) {
      addFavorite(
        id: id,
        name: name,
        category: category,
        price: price,
        description: description,
        sizes: sizes,
        colors: colors,
        imagePath: imagePath,
      );
    } else {
      removeFavoriteById(id);
    }
  }
  Future<void> _saveFavorites() async {
    final prefs = await SharedPreferences.getInstance();

    final data = favoritesNotifier.value
        .map((item) => jsonEncode(item.toJson()))
        .toList();

    await prefs.setStringList(_storageKey, data);
  }

  Future<void> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();

    final raw = prefs.getStringList(_storageKey) ?? [];

    final items = raw
        .map((item) => FavoriteItem.fromJson(jsonDecode(item)))
        .toList();

    favoritesNotifier.value = items;
  }
}