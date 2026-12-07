import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/constants.dart';
import 'core/router.dart';

void main() {
  runApp(const ProviderScope(child: BharatLensApp()));
}

class BharatLensApp extends StatelessWidget {
  const BharatLensApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'BHARAT-LENS | National Landslide Early Warning',
      debugShowCheckedModeBanner: false,
      routerConfig: AppRouter.router,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.slate50,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.nerBlue,
          surface: AppColors.slate50,
        ),
      ),
    );
  }
}
