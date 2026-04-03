import 'package:flutter/material.dart';
import 'package:stegano_ai/core/routing/app_router.dart';
import 'package:stegano_ai/core/theme/app_theme.dart';

void main() {
  runApp(const SteganographyApp());
}

class SteganographyApp extends StatelessWidget {
  const SteganographyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Stegano AI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: AppRouter.router,
    );
  }
}
