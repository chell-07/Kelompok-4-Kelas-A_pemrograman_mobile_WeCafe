import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:wecafe/design_system/app_theme.dart';
import 'package:wecafe/design_system/preview/customer_preview_views.dart';

/// Smart screen wrapping Member 1's [SplashPreview] at `/splash`.
class SplashScreen extends StatelessWidget {
  const SplashScreen({
    super.key,
    this.onContinue,
  });

  /// Optional override used in isolated widget tests.
  final VoidCallback? onContinue;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SplashPreview(
          onContinue: onContinue ?? () => context.push('/scan'),
        ),
      ),
    );
  }
}
