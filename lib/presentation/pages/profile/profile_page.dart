import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:icons_plus/icons_plus.dart';
import 'package:shared_preferences/shared_preferences.dart'; // 👈 NUEVO

import '../../../core/constants/app_colors.dart';
import '../../routes/app_routes.dart';
import '../favorites/favorites_page.dart';
import 'edit_profile_page.dart';
import 'notifications_page.dart';
import 'orders_page.dart';

class ProfilePage extends StatefulWidget { // 👈 antes era StatelessWidget
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String _name = 'Tu nombre';
  String _email = 'tu.correo@ejemplo.com';
  String _phone = ''; // para WhatsApp

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _name = prefs.getString('user_name') ?? _name;
      _email = prefs.getString('user_email') ?? _email;
      _phone = prefs.getString('user_phone') ?? _phone;
    });
  }

  Future<void> _openWhatsApp() async {
    // Usa el teléfono guardado, o uno por defecto si está vacío
    final phone = _phone.isNotEmpty ? _phone : '+573001234567';
    final message =
        Uri.encodeComponent('Hola, tengo una consulta sobre mi pedido.');
    final url = Uri.parse('https://wa.me/$phone?text=$message');

    await launchUrl(url, mode: LaunchMode.externalApplication);
  }

  void _logout(BuildContext context) {
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.login,
      (route) => false,
    );
  }

  Future<void> _goToEditProfile() async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => const EditProfilePage(),
      ),
    );

    // Si volvemos con "true", recargamos los datos
    if (changed == true) {
      await _loadProfile();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          // Encabezado con foto y datos
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                Stack(
                  children: [
                    const CircleAvatar(
                      radius: 32,
                      backgroundColor: AppColors.primaryLight,
                      child: Icon(
                        Icons.person,
                        size: 32,
                        color: AppColors.primary,
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        padding: const EdgeInsets.all(4),
                        child: const Icon(
                          Icons.edit,
                          color: Colors.white,
                          size: 14,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _email,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          Expanded(
            child: ListView(
              children: [
                const SizedBox(height: 8),

                // Editar perfil
                ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: const Text('Editar perfil'),
                  trailing:
                      const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                  onTap: _goToEditProfile, // 👈 ahora usamos el método que recarga
                ),

                // Mis pedidos
                ListTile(
                  leading: const Icon(Icons.receipt_long_outlined),
                  title: const Text('Mis pedidos'),
                  trailing:
                      const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const OrdersPage(),
                      ),
                    );
                  },
                ),

                // Mis favoritos
                ListTile(
                  leading: const Icon(Icons.favorite_border),
                  title: const Text('Mis favoritos'),
                  trailing:
                      const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const FavoritesPage(),
                      ),
                    );
                  },
                ),

                // Notificaciones
                ListTile(
                  leading: const Icon(Icons.notifications_outlined),
                  title: const Text('Notificaciones'),
                  trailing:
                      const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const NotificationsPage(),
                      ),
                    );
                  },
                ),

                // Atención por WhatsApp
                ListTile(
                  leading: const Icon(
                    Bootstrap.whatsapp,
                    color: Colors.green,
                  ),
                  title: const Text('Atención por WhatsApp'),
                  trailing:
                      const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                  onTap: _openWhatsApp,
                ),

                const SizedBox(height: 8),
                const Divider(),
                const SizedBox(height: 8),

                // Cerrar sesión
                ListTile(
                  leading: const Icon(
                    Icons.logout,
                    color: AppColors.error,
                  ),
                  title: const Text(
                    'Cerrar sesión',
                    style: TextStyle(color: AppColors.error),
                  ),
                  onTap: () => _logout(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
