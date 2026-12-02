import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:wecafe/design_system/app_theme.dart';

/// Pops the active route when possible, or navigates to [fallbackRoute]
/// so deep-linked or `context.go`-opened screens never close the app.
void navigateBackOrFallback(
  BuildContext context, {
  required String fallbackRoute,
}) {
  final router = GoRouter.maybeOf(context);
  if (router != null) {
    if (router.canPop()) {
      router.pop();
    } else {
      router.go(fallbackRoute);
    }
    return;
  }
  Navigator.maybeOf(context)?.maybePop();
}

/// Intercepts the Android/system Back button when the current screen cannot pop
/// directly, redirecting to [fallbackRoute] instead of exiting the application.
class WeCafeBackScope extends StatelessWidget {
  const WeCafeBackScope({
    super.key,
    required this.fallbackRoute,
    required this.child,
    this.onBackPressed,
  });

  final String fallbackRoute;
  final Widget child;
  final VoidCallback? onBackPressed;

  @override
  Widget build(BuildContext context) {
    final canPopDirectly =
        onBackPressed == null &&
        ((GoRouter.maybeOf(context)?.canPop() ??
                Navigator.maybeOf(context)?.canPop()) ??
            false);

    return PopScope(
      canPop: canPopDirectly,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          return;
        }
        if (onBackPressed != null) {
          onBackPressed!();
          return;
        }
        navigateBackOrFallback(context, fallbackRoute: fallbackRoute);
      },
      child: child,
    );
  }
}

/// Compact Blush-Rose back bar rendered above Member 1 preview bodies that
/// do not expose a header back arrow.
class WeCafeBackBar extends StatelessWidget {
  const WeCafeBackBar({
    super.key,
    required this.fallbackRoute,
    this.label = 'Kembali',
    this.onPressed,
  });

  final String fallbackRoute;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.sm,
          AppSpacing.xs,
          AppSpacing.lg,
          0,
        ),
        child: TextButton.icon(
          key: const Key('screen_back_button'),
          onPressed:
              onPressed ??
              () => navigateBackOrFallback(
                context,
                fallbackRoute: fallbackRoute,
              ),
          style: TextButton.styleFrom(
            foregroundColor: AppColors.rosePrimaryDark,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 16),
          label: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
