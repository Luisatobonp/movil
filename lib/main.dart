import 'package:flutter/material.dart';
import 'app.dart';

import 'presentation/pages/favorites/favorites_controller.dart';
import 'presentation/pages/cart/cart_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await FavoritesController.instance.loadFavorites();
  await CartController.instance.loadCart();

  runApp(const DamaBellaApp());
}
