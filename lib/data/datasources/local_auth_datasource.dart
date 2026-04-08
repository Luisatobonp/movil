import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class LocalAuthDataSource {
  LocalAuthDataSource._();
  static final LocalAuthDataSource instance = LocalAuthDataSource._();

  static const _keyUser = 'auth_user';

  /// Guarda los datos de la usuaria en local storage
  Future<void> saveUser({
    required String fullName,
    required String documentType,
    required String documentNumber,
    required String email,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final data = {
      'fullName': fullName,
      'documentType': documentType,
      'documentNumber': documentNumber,
      'email': email,
      'password': password,
    };

    await prefs.setString(_keyUser, jsonEncode(data));
  }

  /// Obtiene el usuario guardado (o null si no hay nada)
  Future<Map<String, dynamic>?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyUser);
    if (raw == null) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  /// Devuelve true si ya existe una usuaria registrada
  Future<bool> hasUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_keyUser);
  }

  /// Valida email y password. Retorna:
  /// - 'ok' -> credenciales correctas
  /// - 'no_user' -> no hay usuario guardado
  /// - 'email' -> el correo no coincide
  /// - 'password' -> la contraseña no coincide
  Future<String> validateCredentials({
    required String email,
    required String password,
  }) async {
    final user = await getUser();
    if (user == null) return 'no_user';

    if (user['email'] != email) return 'email';
    if (user['password'] != password) return 'password';

    return 'ok';
  }
}
