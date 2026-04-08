import 'package:flutter/material.dart';
import 'core/themes/app_theme.dart';
import 'presentation/routes/app_router.dart';
import 'presentation/routes/app_routes.dart';

class DamaBellaApp extends StatelessWidget {
  const DamaBellaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dama Bella',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: AppRoutes.login,
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }
}
