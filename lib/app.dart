import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wecafe/core/router/app_router.dart';
import 'package:wecafe/design_system/app_theme.dart';

/// Root widget for the WeCafe mobile application.
class WeCafeApp extends ConsumerWidget {
  const WeCafeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'WeCafe',
      theme: AppTheme.lightTheme,
      routerConfig: router,
    );
  }
}
