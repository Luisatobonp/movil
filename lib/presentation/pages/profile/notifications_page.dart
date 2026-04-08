import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  bool _promo = true;
  bool _orderStatus = true;
  bool _news = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notificaciones'),
      ),
      body: SafeArea(
        child: Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              SwitchListTile(
                value: _promo,
                activeColor: AppColors.primary,
                title: const Text('Promociones y descuentos'),
                subtitle: const Text(
                  'Recibe ofertas especiales y novedades.',
                  style: TextStyle(fontSize: 12),
                ),
                onChanged: (v) => setState(() => _promo = v),
              ),
              SwitchListTile(
                value: _orderStatus,
                activeColor: AppColors.primary,
                title: const Text('Estado de mis pedidos'),
                subtitle: const Text(
                  'Notificaciones cuando cambie el estado de tu pedido.',
                  style: TextStyle(fontSize: 12),
                ),
                onChanged: (v) => setState(() => _orderStatus = v),
              ),
              SwitchListTile(
                value: _news,
                activeColor: AppColors.primary,
                title: const Text('Nuevas colecciones'),
                subtitle: const Text(
                  'Sé la primera en conocer las nuevas colecciones.',
                  style: TextStyle(fontSize: 12),
                ),
                onChanged: (v) => setState(() => _news = v),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
