import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import 'cart_controller.dart';
import 'order_checkout_page.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = CartController.instance;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Carrito de compras'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // ---------- LISTA DE ITEMS ----------
            Expanded(
              child: ValueListenableBuilder<List<CartItem>>(
                valueListenable: cart.itemsNotifier,
                builder: (context, items, _) {
                  if (items.isEmpty) {
                    return const Center(
                      child: Text(
                        'Tu carrito está vacío',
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
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      return _CartItemTile(item: items[index]);
                    },
                  );
                },
              ),
            ),

            // ---------- TOTAL + BOTONES ----------
            ValueListenableBuilder<List<CartItem>>(
              valueListenable: cart.itemsNotifier,
              builder: (context, items, _) {
                if (items.isEmpty) return const SizedBox.shrink();

                final total = cart.total;

                return Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 4,
                        offset: Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'Total:',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '\$$total',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // BOTÓN CONTINUAR
                      ElevatedButton(
                        onPressed: () async {
                          // 👈 NUEVO: sincroniza datos del usuario registrado con el envío
                          await cart.syncShippingWithProfile();

                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const OrderCheckoutPage(),
                            ),
                          );
                        },
                        child: const Text('Continuar con el pedido'),
                      ),

                      const SizedBox(height: 8),

                      // BOTÓN VOLVER
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text(
                          '← Seguir comprando',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _CartItemTile extends StatelessWidget {
  final CartItem item;

  const _CartItemTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final cart = CartController.instance;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ---------- IMAGEN REAL ----------
          Container(
            width: 64,
            height: 80,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: AppColors.primaryLight,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                item.product.imagePath,
                fit: BoxFit.cover,
              ),
            ),
          ),

          const SizedBox(width: 12),

          // ---------- INFO DEL PRODUCTO ----------
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.product.category,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      'Talla: ${item.size}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Row(
                      children: [
                        const Text(
                          'Color: ',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        CircleAvatar(
                          radius: 8,
                          backgroundColor: item.color,
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '\$${item.product.price}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),

          // ---------- CONTROLES ----------
          Column(
            children: [
              IconButton(
                icon: const Icon(Icons.close, size: 18),
                onPressed: () => cart.removeItem(item),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove, size: 18),
                    onPressed: () => cart.decrementQuantity(item),
                  ),
                  Text(
                    '${item.quantity}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add, size: 18),
                    onPressed: () => cart.incrementQuantity(item),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}


