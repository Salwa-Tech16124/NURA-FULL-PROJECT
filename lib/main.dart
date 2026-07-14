import 'package:flutter/material.dart';
import 'package:mobile/config/theme/app_theme.dart';
import 'package:mobile/core/utils/app_router.dart';

void main() {
  runApp(const NuraApp());
}

class NuraApp extends StatelessWidget {
  const NuraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NURA',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      initialRoute: AppRouter.splash,
      onGenerateRoute: AppRouter.generateRoute,
    );
  }
}
