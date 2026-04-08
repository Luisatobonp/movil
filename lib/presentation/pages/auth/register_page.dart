import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; // 👈 NUEVO
import '../../../core/constants/app_colors.dart';
import '../../routes/app_routes.dart';
import '../../../data/datasources/local_auth_datasource.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  final _fullNameController = TextEditingController();
  final _docTypeController = TextEditingController();
  final _docNumberController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _password2Controller = TextEditingController();

  // 👇 NUEVO
  final _addressController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _fullNameController.dispose();
    _docTypeController.dispose();
    _docNumberController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _password2Controller.dispose();
    _addressController.dispose(); // 👈 NUEVO
    super.dispose();
  }

  void _showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  bool _isValidEmail(String value) {
    final emailRegex = RegExp(r'^[\w\.-]+@[\w\.-]+\.\w{2,}$');
    return emailRegex.hasMatch(value.trim());
  }

  Future<void> _onRegisterPressed() async {
    // Validaciones
    if (!_formKey.currentState!.validate()) {
      _showMessage('Por favor corrige los campos marcados en rojo.');
      return;
    }

    final fullName = _fullNameController.text.trim();
    final docType = _docTypeController.text.trim();
    final docNumber = _docNumberController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final address = _addressController.text.trim(); // 👈 NUEVO

    setState(() => _isLoading = true);

    try {
      final auth = LocalAuthDataSource.instance;

      await auth.saveUser(
        fullName: fullName,
        documentType: docType,
        documentNumber: docNumber,
        email: email,
        password: password,
      );

      // Guardar datos del perfil
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_name', fullName);
      await prefs.setString('user_email', email);
      await prefs.setString('user_phone', '');
      await prefs.setString('user_password', password);
      await prefs.setString('user_address', address); // 👈 NUEVO

      if (!mounted) return;

      _showMessage('Cuenta creada correctamente. Ahora puedes iniciar sesión.');

      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.login,
        (route) => false,
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Crear tu cuenta'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Center(
          child: Container(
            width: size.width * 0.9,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Crea tu cuenta',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Ingresa tus datos para continuar',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Nombre
                  const Text('Nombre completo'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _fullNameController,
                    decoration: const InputDecoration(
                      hintText: 'Ej: Luisa Tobón',
                    ),
                    validator: (value) {
                      final text = value?.trim() ?? '';
                      if (text.isEmpty) return 'Por favor ingresa tu nombre completo.';
                      if (text.length < 3) return 'El nombre debe tener al menos 3 caracteres.';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  // Tipo documento
                  const Text('Tipo de documento'),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    value: _docTypeController.text.isNotEmpty ? _docTypeController.text : null,
                    decoration: const InputDecoration(
                      hintText: 'Selecciona un tipo',
                    ),
                    items: const [
                      DropdownMenuItem(value: 'CC', child: Text('CC (Cédula de ciudadanía)')),
                      DropdownMenuItem(value: 'TI', child: Text('TI (Tarjeta de identidad)')),
                      DropdownMenuItem(value: 'Pasaporte', child: Text('Pasaporte')),
                    ],
                    onChanged: (value) {
                      setState(() => _docTypeController.text = value ?? '');
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Selecciona un tipo de documento.';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  // Número doc
                  const Text('Número de documento'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _docNumberController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      hintText: 'Ej: 1234567890',
                    ),
                    validator: (value) {
                      final text = value?.trim() ?? '';
                      if (text.isEmpty) return 'Ingresa el número de documento.';
                      if (!RegExp(r'^\d+$').hasMatch(text)) return 'Solo se permiten números.';
                      if (text.length < 5) return 'Revisa el número de documento.';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  // NUEVO CAMPO DIRECCIÓN
                  const Text('Dirección'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _addressController,
                    decoration: const InputDecoration(
                      hintText: 'Ej: Calle 45 #12-30, Apto 301',
                    ),
                    validator: (value) {
                      final text = value?.trim() ?? '';
                      if (text.isEmpty) return 'Ingresa tu dirección.';
                      if (text.length < 5) return 'La dirección es demasiado corta.';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  // Correo
                  const Text('Correo electrónico'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      hintText: 'tu.correo@ejemplo.com',
                    ),
                    validator: (value) {
                      final text = value?.trim() ?? '';
                      if (text.isEmpty) return 'Ingresa tu correo electrónico.';
                      if (!_isValidEmail(text)) return 'Ingresa un correo válido.';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  // Contraseña
                  const Text('Contraseña'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      hintText: 'Mínimo 6 caracteres',
                    ),
                    validator: (value) {
                      final text = value ?? '';
                      if (text.isEmpty) return 'Ingresa una contraseña.';
                      if (text.length < 6) return 'La contraseña debe tener al menos 6 caracteres.';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  // Confirmar contraseña
                  const Text('Confirmar contraseña'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _password2Controller,
                    obscureText: true,
                    decoration: const InputDecoration(
                      hintText: 'Repite tu contraseña',
                    ),
                    validator: (value) {
                      final text = value ?? '';
                      if (text.isEmpty) return 'Confirma tu contraseña.';
                      if (text != _passwordController.text) return 'Las contraseñas no coinciden.';
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),

                  ElevatedButton(
                    onPressed: _isLoading ? null : _onRegisterPressed,
                    child: _isLoading
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Crear cuenta'),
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
