import 'package:flutter/material.dart';

class FavoriteItem {
  final String name;
  final String category;
  final int price;
  final String description;
  final List<String> sizes;
  final List<Color> colors;
  final String imagePath;

  FavoriteItem({
    required this.name,
    required this.category,
    required this.price,
    required this.description,
    required this.sizes,
    required this.colors,
    required this.imagePath,
  });
}

class FavoritesController {
  FavoritesController._();
  static final FavoritesController instance = FavoritesController._();

  final ValueNotifier<List<FavoriteItem>> favoritesNotifier =
      ValueNotifier<List<FavoriteItem>>([]);

  List<FavoriteItem> get favorites =>
      List.unmodifiable(favoritesNotifier.value);

  bool isFavorite(String name) {
    return favoritesNotifier.value.any((item) => item.name == name);
  }

  void addFavorite({
    required String name,
    required String category,
    required int price,
    required String description,
    required List<String> sizes,
    required List<Color> colors,
    required String imagePath,
  }) {
    final current = List<FavoriteItem>.from(favoritesNotifier.value);

    if (current.any((item) => item.name == name)) return;

    current.add(
      FavoriteItem(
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
  }

  void removeFavoriteByName(String name) {
    final current = List<FavoriteItem>.from(favoritesNotifier.value);

    current.removeWhere((item) => item.name == name);
    favoritesNotifier.value = current;
  }

  void toggleFavorite({
    required String name,
    required String category,
    required int price,
    required String description,
    required List<String> sizes,
    required List<Color> colors,
    required String imagePath,
  }) {
    if (isFavorite(name)) {
      removeFavoriteByName(name);
    } else {
      addFavorite(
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
        name: name,
        category: category,
        price: price,
        description: description,
        sizes: sizes,
        colors: colors,
        imagePath: imagePath,
      );
    } else {
      removeFavoriteByName(name);
    }
  }
}


