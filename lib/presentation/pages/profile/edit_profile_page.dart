import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/app_colors.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  bool _validName = true;
  bool _validEmail = true;
  bool _validPhone = true;

  // 👉 Teléfono ya NO es obligatorio, solo nombre y correo
  bool get _isFormValid =>
      _validName &&
      _validEmail &&
      _validPhone &&
      _nameCtrl.text.trim().isNotEmpty &&
      _emailCtrl.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    _nameCtrl.text = prefs.getString('user_name') ?? "";
    _emailCtrl.text = prefs.getString('user_email') ?? "";
    _phoneCtrl.text = prefs.getString('user_phone') ?? "";

    // Inicializamos las validaciones con los valores cargados
    _validateName(_nameCtrl.text);
    _validateEmail(_emailCtrl.text);
    _validatePhone(_phoneCtrl.text);
    setState(() {});
  }

  void _validateName(String value) {
    setState(() => _validName = value.trim().length >= 3);
  }

  void _validateEmail(String value) {
    final emailRegex = RegExp(r'^[\w\.-]+@[\w\.-]+\.\w{2,}$');
    setState(() => _validEmail = emailRegex.hasMatch(value.trim()));
  }

  void _validatePhone(String value) {
    // 👉 Teléfono opcional: si está vacío, es válido
    if (value.trim().isEmpty) {
      setState(() => _validPhone = true);
      return;
    }
    final clean = value.replaceAll(RegExp(r'\D'), '');
    setState(() => _validPhone = clean.length >= 10);
  }

  Future<void> _saveProfile() async {
    if (!_isFormValid) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', _nameCtrl.text.trim());
    await prefs.setString('user_email', _emailCtrl.text.trim());
    await prefs.setString('user_phone', _phoneCtrl.text.trim());

    Navigator.pop(context, true); // enviamos "true" al perfil
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Editar perfil"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Nombre
            TextField(
              controller: _nameCtrl,
              onChanged: _validateName,
              decoration: InputDecoration(
                labelText: "Nombre completo",
                errorText:
                    _validName ? null : "Debe tener al menos 3 caracteres",
              ),
            ),
            const SizedBox(height: 16),

            // Email
            TextField(
              controller: _emailCtrl,
              onChanged: _validateEmail,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: "Correo electrónico",
                errorText: _validEmail ? null : "Ingrese un correo válido",
              ),
            ),
            const SizedBox(height: 16),

            // Teléfono (OPCIONAL)
            TextField(
              controller: _phoneCtrl,
              onChanged: _validatePhone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: "Teléfono (opcional)",
                errorText:
                    _validPhone ? null : "Debe tener al menos 10 dígitos",
              ),
            ),

            const SizedBox(height: 40),

            // Botón Guardar
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isFormValid ? _saveProfile : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      _isFormValid ? AppColors.primary : Colors.grey,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  "Guardar cambios",
                  style: TextStyle(fontSize: 15, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

