import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../catalog/catalog_page.dart' show CatalogPage, Product;
import '../catalog/product_detail_page.dart';

class HomeStartPage extends StatefulWidget {
  const HomeStartPage({super.key});

  @override
  State<HomeStartPage> createState() => _HomeStartPageState();
}

class _HomeStartPageState extends State<HomeStartPage> {
  final PageController _pageController = PageController(viewportFraction: 0.9);
  int _currentPage = 0;

  // “Lo nuevo” — estos productos se usarán también en el carrusel
  final List<_HomeProduct> _newProducts = const [
    _HomeProduct(
      name: 'Bohio',
      price: 129000,
      imagePath: 'assets/images/products/bohio.jpeg',
      category: 'Sets',
      description:
          'Set que incluye vestido de baño y pareo, ideal para días soleados en la playa.',
    ),
    _HomeProduct(
      name: 'Enterizo negro',
      price: 169000,
      imagePath: 'assets/images/products/enterizo_negro.jpeg',
      category: 'Enterizos',
      description:
          'Enterizo negro elegante, perfecto para eventos de noche. Ajuste favorecedor y caída fluida.',
    ),
    _HomeProduct(
      name: 'Set negro',
      price: 149000,
      imagePath: 'assets/images/products/setnegro.jpeg',
      category: 'Sets',
      description: 'Set negro corto, ideal para ocasiones especiales.',
    ),
    _HomeProduct(
      name: 'Vestido blanco',
      price: 139900,
      imagePath: 'assets/images/products/vestido_blanco.jpeg',
      category: 'Vestidos cortos',
      description:
          'Vestido corto, ideal para cualquier outfit y brinda versatilidad.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _openCatalog({String? category}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CatalogPage(initialCategory: category),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Dama Bella',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Encuentra tu próximo outfit exclusivo ✨',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),

            // ---------------- CARRUSEL ----------------
            SizedBox(
              height: 220,
              child: PageView.builder(
                controller: _pageController,
                itemCount: _newProducts.length, // usamos productos reales
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                itemBuilder: (context, index) {
                  final p = _newProducts[index];

                  return AnimatedBuilder(
                    animation: _pageController,
                    builder: (context, child) {
                      double scale = 1.0;
                      if (_pageController.position.haveDimensions) {
                        final page = _pageController.page ?? 0.0;
                        final diff = (page - index).abs();
                        scale = 1 - (diff * 0.08).clamp(0.0, 0.2);
                      }
                      return Transform.scale(scale: scale, child: child);
                    },
                    child: GestureDetector(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ProductDetailPage(
                              product: Product(
                                name: p.name,
                                category: p.category,
                                price: p.price,
                                description: p.description,
                                sizes: const ['S', 'M', 'L'],
                                colors: const [Colors.white, Colors.black],
                                imagePath: p.imagePath,
                              ),
                              initialIsFavorite: false,
                            ),
                          ),
                        );
                      },
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          color: AppColors.primaryLight,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: Image.asset(
                            p.imagePath,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 8),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _newProducts.length,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  height: 6,
                  width: _currentPage == index ? 18 : 6,
                  decoration: BoxDecoration(
                    color: _currentPage == index
                        ? AppColors.primary
                        : AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // ---------------- LO NUEVO ----------------
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Lo nuevo',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    overlayColor: Colors.transparent,
                  ),
                  onPressed: () => _openCatalog(),
                  child: const Text('Ver todo'),
                ),
              ],
            ),

            const SizedBox(height: 8),

            SizedBox(
              height: 230,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _newProducts.length,
                itemBuilder: (context, index) {
                  final p = _newProducts[index];
                  return _NewProductCard(product: p);
                },
              ),
            ),

            const SizedBox(height: 24),

            // ---------------- CATEGORÍAS ----------------
            const Text(
              'Categorías',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),

            GridView.count(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 3.4,
              children: [
                _CategoryCard(
                  label: 'Sets',
                  icon: Icons.collections_outlined,
                  onTap: () => _openCatalog(category: 'Sets'),
                ),
                _CategoryCard(
                  label: 'Enterizos',
                  icon: Icons.view_day_outlined,
                  onTap: () => _openCatalog(category: 'Enterizos'),
                ),
                _CategoryCard(
                  label: 'Vestidos largos',
                  icon: Icons.checkroom_outlined,
                  onTap: () => _openCatalog(category: 'Vestidos largos'),
                ),
                _CategoryCard(
                  label: 'Vestidos cortos',
                  icon: Icons.style_outlined,
                  onTap: () => _openCatalog(category: 'Vestidos cortos'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------- MODELO SIMPLE PARA HOME ----------------
class _HomeProduct {
  final String name;
  final int price;
  final String imagePath;
  final String category;
  final String description;

  const _HomeProduct({
    required this.name,
    required this.price,
    required this.imagePath,
    required this.category,
    required this.description,
  });
}

// ---------------- CARD DE LO NUEVO ----------------
class _NewProductCard extends StatelessWidget {
  final _HomeProduct product;

  const _NewProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    final catalogProduct = Product(
      name: product.name,
      category: product.category,
      price: product.price,
      description: product.description,
      sizes: const ['S', 'M', 'L'],
      colors: const [Colors.white, Colors.black],
      imagePath: product.imagePath,
    );

    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ProductDetailPage(
              product: catalogProduct,
              initialIsFavorite: false,
            ),
          ),
        );
      },
      child: Container(
        width: 150,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(18)),
                child: Image.asset(
                  product.imagePath,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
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
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Text(
                '\$${product.price}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------- CARD DE CATEGORÍA ----------------
class _CategoryCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
