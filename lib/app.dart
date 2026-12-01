import 'package:flutter/material.dart';
import 'design_system/app_theme.dart';
import 'design_system/ui_preview_gallery.dart';

class WeCafeApp extends StatelessWidget {
  const WeCafeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'WeCafe',
      theme: AppTheme.lightTheme,
      // Temporary entry point for local UI/UX preview testing (Member 2 owns lib/app.dart).
      home: const UiPreviewGallery(),
    );
  }
}
