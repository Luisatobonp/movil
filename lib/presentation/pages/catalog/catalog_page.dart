import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../cart/cart_page.dart';
import '../cart/cart_controller.dart';
import '../favorites/favorites_controller.dart';
import 'product_detail_page.dart';

class Product {
  final String name;
  final String category; // Sets, Enterizos, Vestidos largos, Vestidos cortos
  final int price;
  final String description;
  final List<String> sizes;
  final List<Color> colors;
  final String imagePath;

  const Product({
    required this.name,
    required this.category,
    required this.price,
    required this.description,
    required this.sizes,
    required this.colors,
    required this.imagePath,
  });
}

class CatalogPage extends StatefulWidget {
  final String? initialCategory; // filtro inicial opcional

  const CatalogPage({super.key, this.initialCategory});

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  // Categorías disponibles
  static const String allFilter = 'Todos';
  static const List<String> _filters = [
    allFilter,
    'Vestidos cortos',
    'Vestidos largos',
    'Sets',
    'Enterizos',
  ];

  // Productos
  final List<Product> _products = const [
    Product(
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
      name: 'Set negro',
      category: 'Sets',
      price: 149000,
      description: 'Set negro corto, ideal para ocasiones especiales',
      sizes: ['XS', 'S', 'M', 'L'],
      colors: [
        Colors.black,
        Colors.white,
      ],
      imagePath: 'assets/images/products/setnegro.jpeg',
    ),
    Product(
      name: 'Vestido blanco',
      category: 'Vestidos cortos', // vestido corto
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

  String _selectedCategory = allFilter;

  @override
  void initState() {
    super.initState();
    // Si viene un filtro desde el inicio, lo aplicamos
    if (widget.initialCategory != null &&
        _filters.contains(widget.initialCategory)) {
      _selectedCategory = widget.initialCategory!;
    }
  }

  List<Product> get _filteredProducts {
    if (_selectedCategory == allFilter) return _products;
    return _products
        .where((p) => p.category == _selectedCategory)
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final cart = CartController.instance;
    final favs = FavoritesController.instance; // (se sigue usando en el grid)

    return Theme(
      data: Theme.of(context).copyWith(
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        hoverColor: Colors.transparent,
      ),
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text('Catálogo'),
          actions: [
            // Carrito con badge (igual que antes, pero en el AppBar)
            ValueListenableBuilder<List<CartItem>>(
              valueListenable: cart.itemsNotifier,
              builder: (context, items, _) {
                final int count = items.fold<int>(
                  0,
                  (sum, item) => sum + item.quantity,
                );

                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    IconButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const CartPage(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.shopping_bag_outlined),
                    ),
                    if (count > 0)
                      Positioned(
                        right: 6,
                        top: 6,
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            count.toString(),
                            style: const TextStyle(
                              fontSize: 10,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
            IconButton(
              onPressed: () {
                // Más adelante: buscador
              },
              icon: const Icon(Icons.search),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Filtros en 2 filas (Wrap)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _filters.map((filter) {
                    return _FilterChip(
                      label: filter,
                      selected: _selectedCategory == filter,
                      onTap: () {
                        setState(() {
                          _selectedCategory = filter;
                        });
                      },
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 8),

              // Grid de productos filtrados
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GridView.builder(
                    itemCount: _filteredProducts.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.57, // un poquito más alto que 0.58
                    ),
                    itemBuilder: (context, index) {
                      final product = _filteredProducts[index];
                      final isFavorite = favs.isFavorite(product.name);

                      // 👉 función reutilizable para navegar al detalle
                      void openDetail() {
                        Navigator.push(
                          context,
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
                                setState(() {});
                              },
                            ),
                          ),
                        );
                      }

                      return GestureDetector(
                        onTap: openDetail,
                        child: _ProductCard(
                          product: product,
                          isFavorite: isFavorite,
                          onFavoriteToggle: () {
                            FavoritesController.instance.toggleFavorite(
                              name: product.name,
                              category: product.category,
                              price: product.price,
                              description: product.description,
                              sizes: product.sizes,
                              colors: product.colors,
                              imagePath: product.imagePath,
                            );
                            setState(() {});
                          },
                          onViewMore: openDetail, // botón "Ver más"
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Chip de filtro clickable
class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 4), // separación mínima extra
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: selected ? Colors.white : AppColors.textPrimary,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

// Card de producto
class _ProductCard extends StatelessWidget {
  final Product product;
  final bool isFavorite;
  final VoidCallback onFavoriteToggle;
  final VoidCallback onViewMore;

  const _ProductCard({
    required this.product,
    required this.isFavorite,
    required this.onFavoriteToggle,
    required this.onViewMore,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.06),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Imagen + botón de favorito
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(18),
                ),
                child: Image.asset(
                  product.imagePath,
                  fit: BoxFit.cover,
                  height: 160,
                  width: double.infinity,
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: InkWell(
                  onTap: onFavoriteToggle,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.85),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      size: 18,
                      color: isFavorite ? Colors.red : Colors.black,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              product.category,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            child: Text(
              product.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          const SizedBox(height: 4),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              '\$${product.price}',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),

          const SizedBox(height: 8),

          // Botón perfectamente alineado
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: SizedBox(
              width: double.infinity,
              height: 34,
              child: ElevatedButton(
                onPressed: onViewMore,
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Ver más',
                  style: TextStyle(fontSize: 13),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
