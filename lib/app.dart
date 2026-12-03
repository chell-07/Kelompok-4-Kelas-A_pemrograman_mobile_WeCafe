import 'package:flutter/material.dart';

import 'design_system/app_theme.dart';
import 'design_system/ui_preview_gallery.dart';
import 'design_system/widgets/touch_ripple_overlay.dart';

class WeCafeApp extends StatelessWidget {
  const WeCafeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'WeCafe',
      theme: AppTheme.lightTheme,
      builder: (context, child) =>
          TouchRippleOverlay(child: child ?? const SizedBox.shrink()),
      // Temporary entry point for local UI/UX preview testing (Member 2 owns lib/app.dart).
      home: const UiPreviewGallery(),
    );
  }
}
