import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import 'cart_controller.dart';

class EditShippingPage extends StatefulWidget {
  const EditShippingPage({super.key});

  @override
  State<EditShippingPage> createState() => _EditShippingPageState();
}

class _EditShippingPageState extends State<EditShippingPage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameCtrl;
  late TextEditingController _addressCtrl;
  late TextEditingController _cityCtrl;
  late TextEditingController _postalCodeCtrl;
  late TextEditingController _phoneCtrl;

  @override
  void initState() {
    super.initState();
    final shipping = CartController.instance.shippingInfo;
    _nameCtrl = TextEditingController(text: shipping.fullName);
    _addressCtrl = TextEditingController(text: shipping.address);
    _cityCtrl = TextEditingController(text: shipping.city);
    _postalCodeCtrl = TextEditingController(text: shipping.postalCode);
    _phoneCtrl = TextEditingController(text: shipping.phone);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _cityCtrl.dispose();
    _postalCodeCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final controller = CartController.instance;
    controller.updateShipping(
      ShippingInfo(
        fullName: _nameCtrl.text.trim(),
        address: _addressCtrl.text.trim(),
        city: _cityCtrl.text.trim(),
        postalCode: _postalCodeCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar información de envío'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Detalles de envío',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),

                  const Text('Nombre completo'),
                  const SizedBox(height: 4),
                  TextFormField(
                    controller: _nameCtrl,
                    validator: (value) =>
                        value == null || value.isEmpty ? 'Requerido' : null,
                  ),
                  const SizedBox(height: 12),

                  const Text('Dirección'),
                  const SizedBox(height: 4),
                  TextFormField(
                    controller: _addressCtrl,
                    validator: (value) =>
                        value == null || value.isEmpty ? 'Requerido' : null,
                  ),
                  const SizedBox(height: 12),

                  const Text('Ciudad'),
                  const SizedBox(height: 4),
                  TextFormField(
                    controller: _cityCtrl,
                    validator: (value) =>
                        value == null || value.isEmpty ? 'Requerido' : null,
                  ),
                  const SizedBox(height: 12),

                  const Text('Código postal'),
                  const SizedBox(height: 4),
                  TextFormField(
                    controller: _postalCodeCtrl,
                  ),
                  const SizedBox(height: 12),

                  const Text('Número de teléfono'),
                  const SizedBox(height: 4),
                  TextFormField(
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 20),

                  ElevatedButton(
                    onPressed: _save,
                    child: const Text('Guardar cambios'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.primary),
                    ),
                    child: const Text(
                      'Cancelar',
                      style: TextStyle(color: AppColors.primary),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

