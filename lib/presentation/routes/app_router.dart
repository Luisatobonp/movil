import 'package:flutter/material.dart';
import '../pages/auth/login_page.dart';
import '../pages/auth/register_page.dart';
import '../pages/auth/forgot_password_page.dart';
import '../pages/home/home_page.dart';
import 'app_routes.dart';

class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.login:
        return _fade(const LoginPage());
      case AppRoutes.register:
        return _fade(const RegisterPage());
      case AppRoutes.forgotPassword:
        return _fade(const ForgotPasswordPage());
      case AppRoutes.home:
        return _fade(const HomePage());
      default:
        return _fade(const LoginPage());
    }
  }

  static PageRoute _fade(Widget child) {
    return PageRouteBuilder(
      pageBuilder: (_, __, ___) => child,
      transitionsBuilder: (_, animation, __, child) {
        return FadeTransition(opacity: animation, child: child);
      },
    );
  }
}
