import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/light_theme.dart';
import 'core/theme/dark_theme.dart';
import 'routes/app_routes.dart';
import 'routes/route_names.dart';

class HeartAbleApp extends ConsumerWidget {
  const HeartAbleApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'HeartAble ❤️',
      debugShowCheckedModeBanner: false,
      theme: getLightTheme(),
      darkTheme: getDarkTheme(),
      themeMode: ThemeMode.light, // Default light theme
      initialRoute: RouteNames.splash,
      routes: AppRoutes.getRoutes(),
      onGenerateRoute: AppRoutes.onGenerateRoute,
    );
  }
}
