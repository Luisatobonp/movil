import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import 'favorites_controller.dart';
import '../catalog/catalog_page.dart';
import '../catalog/product_detail_page.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final favs = FavoritesController.instance;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Mis favoritos'),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ValueListenableBuilder<List<FavoriteItem>>(
                valueListenable: favs.favoritesNotifier,
                builder: (context, items, _) {
                  if (items.isEmpty) {
                    return const Center(
                      child: Text(
                        'Aún no has añadido prendas a tus favoritos.',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: items.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final fav = items[index];

                      final product = Product(
                        name: fav.name,
                        category: fav.category,
                        price: fav.price,
                        description: fav.description,
                        sizes: fav.sizes,
                        colors: fav.colors,
                        imagePath: fav.imagePath,
                      );

                      return _FavoriteItemCard(
                        product: product,
                        onRemove: () {
                          FavoritesController.instance
                              .removeFavoriteByName(fav.name);
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}


class _FavoriteItemCard extends StatelessWidget {
  final Product product;
  final VoidCallback onRemove;

  const _FavoriteItemCard({
    required this.product,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final favs = FavoritesController.instance;
    final isFavorite = favs.isFavorite(product.name);

    return Material(                           // 👈 NUEVO: da superficie de Material
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ProductDetailPage(
                product: product,
                initialIsFavorite: isFavorite,
                onFavoriteChanged: (value) {
                  FavoritesController.instance.setFavorite(
                    isFavoriteFlag: value,
                    name: product.name,
                    category: product.category,
                    price: product.price,
                    description: product.description,
                    sizes: product.sizes,
                    colors: product.colors,
                    imagePath: product.imagePath,
                  );
                },
              ),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Container(
                width: 64,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    product.imagePath,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      product.category,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '\$${product.price}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onRemove,
                icon: const Icon(Icons.favorite, color: Colors.red),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
