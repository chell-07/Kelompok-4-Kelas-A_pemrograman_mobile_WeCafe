import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/models/cafe_table_model.dart';
import '../../core/models/table_qr_payload.dart';
import '../app_theme.dart';
import '../widgets/widgets.dart';
import 'preview_models.dart';
import 'shared_preview_widgets.dart';

int? parseTableNumberFromQr(String value) {
  return TableQrPayload.tryParse(value)?.tableNumber;
}

bool isQrisPaymentPayload(String value) {
  final fields = _parseEmvTlv(value);
  if (fields == null ||
      fields['00'] != '01' ||
      !const {'11', '12'}.contains(fields['01']) ||
      fields['52'] == null ||
      !RegExp(r'^\d{4}$').hasMatch(fields['52']!) ||
      fields['53'] != '360' ||
      fields['58'] != 'ID' ||
      fields['59']?.isNotEmpty != true ||
      fields['60']?.isNotEmpty != true ||
      fields.keys.lastOrNull != '63' ||
      !RegExp(r'^[0-9A-Fa-f]{4}$').hasMatch(fields['63'] ?? '')) {
    return false;
  }

  return fields.entries
      .where(
        (entry) => int.parse(entry.key) >= 26 && int.parse(entry.key) <= 51,
      )
      .any((entry) {
        final accountInfo = _parseEmvTlv(entry.value);
        final gui = accountInfo?['00'];
        return gui == 'ID.CO.QRIS.WWW';
      });
}

Map<String, String>? _parseEmvTlv(String value) {
  final fields = <String, String>{};
  var offset = 0;

  while (offset < value.length) {
    if (value.length - offset < 4) return null;

    final tag = value.substring(offset, offset + 2);
    if (!RegExp(r'^\d{2}$').hasMatch(tag)) return null;
    final lengthValue = value.substring(offset + 2, offset + 4);
    if (!RegExp(r'^\d{2}$').hasMatch(lengthValue)) return null;
    final length = int.parse(lengthValue);

    offset += 4;
    if (offset + length > value.length || fields.containsKey(tag)) return null;

    fields[tag] = value.substring(offset, offset + length);
    offset += length;
  }

  return fields;
}

// ============================================================================
// 1. Splash Screen
// ============================================================================
class SplashPreview extends StatefulWidget {
  const SplashPreview({
    super.key,
    required this.onContinue,
    this.onLongPressLogo,
  });

  final VoidCallback onContinue;
  final VoidCallback? onLongPressLogo;

  @override
  State<SplashPreview> createState() => _SplashPreviewState();
}

class _SplashPreviewState extends State<SplashPreview>
    with SingleTickerProviderStateMixin {
  late final AnimationController _progressController;
  bool _continued = false;

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3400),
    )..addStatusListener(_handleProgressStatus);
    _progressController.forward();
  }

  void _handleProgressStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) _continue();
  }

  void _continue() {
    if (_continued) return;
    _continued = true;
    widget.onContinue();
  }

  @override
  void dispose() {
    _progressController
      ..removeStatusListener(_handleProgressStatus)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _continue,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFF7F8), Color(0xFFF9DDE3), Color(0xFFFFEDEF)],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: 90,
              right: -55,
              child: _SplashGlow(color: AppColors.rosePrimary),
            ),
            Positioned(
              bottom: 105,
              left: -65,
              child: _SplashGlow(color: AppColors.blushCardStrong),
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(30),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                    child: Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(maxWidth: 420),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xl,
                        vertical: AppSpacing.xxl,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.white.withValues(alpha: 0.76),
                            Colors.white.withValues(alpha: 0.42),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.85),
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.rosePrimaryDark.withValues(
                              alpha: 0.12,
                            ),
                            blurRadius: 32,
                            offset: const Offset(0, 18),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          GestureDetector(
                            onLongPress: widget.onLongPressLogo,
                            child: const WeCafeBrandMark(compact: false),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                            child: AnimatedBuilder(
                              animation: _progressController,
                              builder: (context, _) => LinearProgressIndicator(
                                value: _progressController.value,
                                minHeight: 7,
                                backgroundColor: AppColors.blushSoft,
                                valueColor: const AlwaysStoppedAnimation(
                                  AppColors.rosePrimaryDark,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          const Text(
                            'Menyiapkan pengalaman terbaik untuk Anda',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          const Text(
                            'Kampus Teknik Unhas • Gowa',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SplashGlow extends StatelessWidget {
  const _SplashGlow({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return ImageFiltered(
      imageFilter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
      child: Container(
        width: 190,
        height: 190,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.25),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

// ============================================================================
// 2. Entry / QR Scan / 3 Entry Options
// ============================================================================
class QrEntryPreview extends StatefulWidget {
  const QrEntryPreview({
    super.key,
    required this.isOffline,
    required this.onScanTable,
    required this.onEnterWithoutTable,
    required this.onOpenLoginWithEmail,
    required this.onRetryOffline,
    this.onLongPressLogo,
  });

  final bool isOffline;
  final ValueChanged<TableQrPayload> onScanTable;
  final VoidCallback onEnterWithoutTable;
  final VoidCallback onOpenLoginWithEmail;
  final VoidCallback onRetryOffline;
  final VoidCallback? onLongPressLogo;

  @override
  State<QrEntryPreview> createState() => _QrEntryPreviewState();
}

class _QrEntryPreviewState extends State<QrEntryPreview> {
  final TextEditingController _tableController = TextEditingController();
  String? _tableError;
  bool _isScanning = false;

  @override
  void dispose() {
    _tableController.dispose();
    super.dispose();
  }

  void _submitManualTable() {
    final parsed = int.tryParse(_tableController.text.trim());
    if (parsed == null || parsed <= 0) {
      setState(() => _tableError = 'Masukkan nomor meja valid');
      return;
    }
    setState(() => _tableError = null);
    widget.onScanTable(TableQrPayload(tableNumber: parsed));
  }

  bool _handleTableQr(String rawValue) {
    final payload = TableQrPayload.tryParse(rawValue);
    if (payload == null) {
      setState(() {
        _tableError = 'QR tidak valid. Gunakan nomor meja atau QR meja WeCafe.';
      });
      return false;
    }

    setState(() {
      _isScanning = false;
      _tableError = null;
    });
    widget.onScanTable(payload);
    return true;
  }

  @override
  Widget build(BuildContext context) {
    if (_isScanning) {
      return _buildScanner();
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      child: Column(
        children: [
          WeCafeHeader(
            badgeMode: WeCafeHeaderBadgeMode.none,
            onLongPressLogo: widget.onLongPressLogo,
          ),
          if (widget.isOffline) ...[
            const SizedBox(height: AppSpacing.sm),
            OfflineStatusBanner(onRetry: widget.onRetryOffline),
          ],
          const SizedBox(height: AppSpacing.md),
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxWidth: 400),
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.border),
              boxShadow: [
                BoxShadow(
                  color: AppColors.rosePrimary.withValues(alpha: 0.10),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              children: [
                const Text(
                  'Scan Your Table QR',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.rosePrimaryDark,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Arahkan kamera ke kode QR di meja Anda',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Semantics(
                  button: true,
                  label: 'Buka kamera untuk memindai QR meja',
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _isScanning = true;
                        _tableError = null;
                      });
                    },
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: <Color>[
                              Color(0xFF1F242D),
                              Color(0xFF2D3442),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(AppRadius.xl),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Positioned.fill(
                              child: Padding(
                                padding: const EdgeInsets.all(22),
                                child: CustomPaint(
                                  painter: ViewfinderCornerPainter(),
                                ),
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: AppColors.white.withValues(
                                      alpha: 0.10,
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.qr_code_scanner_rounded,
                                    size: 46,
                                    color: AppColors.white,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.rosePrimary,
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.pill,
                                    ),
                                  ),
                                  child: const Text(
                                    'Ketuk untuk membuka kamera',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _tableController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          hintText: 'Masukkan nomor meja (cth. 23)',
                          fillColor: AppColors.slate100,
                          errorText: _tableError,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    FilledButton(
                      onPressed: _submitManualTable,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(74, 44),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                      ),
                      child: const Text('Masuk'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: widget.onEnterWithoutTable,
                    child: const Text("Haven't Got a table yet?"),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextButton(
            onPressed: widget.onOpenLoginWithEmail,
            child: const Text('Login with email'),
          ),
        ],
      ),
    );
  }

  Widget _buildScanner() {
    return QrCameraScannerPreview(
      title: 'Pindai QR Meja',
      instruction: 'Arahkan kamera ke QR meja berisi nomor meja.',
      errorMessage: _tableError,
      onClose: () => setState(() => _isScanning = false),
      onScan: _handleTableQr,
    );
  }
}

class QrCameraScannerPreview extends StatefulWidget {
  const QrCameraScannerPreview({
    super.key,
    required this.title,
    required this.instruction,
    required this.onScan,
    required this.onClose,
    this.errorMessage,
  });

  final String title;
  final String instruction;
  final String? errorMessage;
  final bool Function(String) onScan;
  final VoidCallback onClose;

  @override
  State<QrCameraScannerPreview> createState() => _QrCameraScannerPreviewState();
}

class _QrCameraScannerPreviewState extends State<QrCameraScannerPreview> {
  bool _scanHandled = false;
  String? _lastRejectedValue;

  void _handleCapture(BarcodeCapture capture) {
    if (_scanHandled) return;

    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue;
      if (value == null || value.isEmpty || value == _lastRejectedValue) {
        continue;
      }

      if (widget.onScan(value)) {
        _scanHandled = true;
        return;
      }
      _lastRejectedValue = value;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFF1F242D),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Kembali',
                  onPressed: widget.onClose,
                  color: AppColors.white,
                  icon: const Icon(Icons.arrow_back),
                ),
                Expanded(
                  child: Text(
                    widget.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                MobileScanner(
                  onDetect: _handleCapture,
                  errorBuilder: (context, error) {
                    final message = switch (error.errorCode) {
                      MobileScannerErrorCode.permissionDenied =>
                        'Izin kamera ditolak. Izinkan akses kamera di pengaturan '
                            'browser atau perangkat, lalu coba lagi.',
                      MobileScannerErrorCode.unsupported =>
                        'Kamera tidak tersedia pada perangkat ini.',
                      _ =>
                        'Kamera tidak dapat dibuka. '
                            '${error.errorDetails?.message ?? error.errorCode.message}',
                    };
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        child: Text(
                          message,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.white),
                        ),
                      ),
                    );
                  },
                ),
                Center(
                  child: SizedBox(
                    width: 260,
                    height: 260,
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: CustomPaint(painter: ViewfinderCornerPainter()),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.xl,
            ),
            child: Text(
              widget.errorMessage ?? widget.instruction,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: widget.errorMessage == null
                    ? AppColors.white
                    : AppColors.cameraAlertRed,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 3. Login with Email
// ============================================================================
class AuthLoginPreview extends StatefulWidget {
  const AuthLoginPreview({
    super.key,
    required this.isOffline,
    required this.currentEmail,
    required this.currentRole,
    required this.onAuthenticate,
    required this.onRegister,
    required this.onBackToEntry,
    required this.onRetryOffline,
    this.onLongPressLogo,
  });

  final bool isOffline;
  final String? currentEmail;
  final PreviewUserRole currentRole;
  final Future<PreviewAuthResult> Function(String email, String password)
  onAuthenticate;
  final Future<PreviewAuthResult> Function(
    String username,
    String email,
    String password,
  )
  onRegister;
  final VoidCallback onBackToEntry;
  final VoidCallback onRetryOffline;
  final VoidCallback? onLongPressLogo;

  @override
  State<AuthLoginPreview> createState() => _AuthLoginPreviewState();
}

class _AuthLoginPreviewState extends State<AuthLoginPreview> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isRegisterMode = false;
  bool _isSubmitting = false;
  bool _obscurePassword = true;
  String? _errorText;

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    final username = _usernameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (_isRegisterMode && username.isEmpty) {
      setState(() => _errorText = 'Masukkan username.');
      return;
    }
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _errorText = 'Masukkan alamat email yang valid.');
      return;
    }
    if (password.isEmpty) {
      setState(() => _errorText = 'Masukkan password.');
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorText = null;
    });
    try {
      final result = _isRegisterMode
          ? await widget.onRegister(username, email, password)
          : await widget.onAuthenticate(email, password);
      if (!mounted) return;
      setState(() {
        _errorText = result.isSuccess ? null : result.errorMessage;
        if (result.confirmationRequired) {
          _isRegisterMode = false;
          _passwordController.clear();
        }
      });
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      child: Column(
        children: [
          WeCafeHeader(
            badgeMode: WeCafeHeaderBadgeMode.none,
            onBack: widget.onBackToEntry,
            onLongPressLogo: widget.onLongPressLogo,
          ),
          if (widget.isOffline) ...[
            const SizedBox(height: AppSpacing.sm),
            OfflineStatusBanner(onRetry: widget.onRetryOffline),
          ],
          const SizedBox(height: AppSpacing.xl),
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxWidth: 400),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.xl,
            ),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.border),
              boxShadow: [
                BoxShadow(
                  color: AppColors.rosePrimary.withValues(alpha: 0.10),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _isRegisterMode ? 'Create Account' : 'Login with Email',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.rosePrimaryDark,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                if (_isRegisterMode) ...[
                  const Padding(
                    padding: EdgeInsets.only(left: 6, bottom: 4),
                    child: Text(
                      'username',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.rosePrimaryDark,
                      ),
                    ),
                  ),
                  TextField(
                    controller: _usernameController,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(hintText: 'Nama kamu'),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                const Padding(
                  padding: EdgeInsets.only(left: 6, bottom: 4),
                  child: Text(
                    'email',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.rosePrimaryDark,
                    ),
                  ),
                ),
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    hintText: 'email@contoh.com',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                const Padding(
                  padding: EdgeInsets.only(left: 6, bottom: 4),
                  child: Text(
                    'password',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.rosePrimaryDark,
                    ),
                  ),
                ),
                TextField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                  decoration: InputDecoration(
                    hintText: 'Masukkan password',
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() => _obscurePassword = !_obscurePassword);
                      },
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 18,
                        color: AppColors.slate700,
                      ),
                    ),
                  ),
                ),
                if (_errorText != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    _errorText!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.error,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      _isRegisterMode
                          ? 'already have account? '
                          : "haven't sign in yet? ",
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontStyle: FontStyle.italic,
                        color: AppColors.rosePrimary,
                      ),
                    ),
                    GestureDetector(
                      onTap: _isSubmitting
                          ? null
                          : () {
                              setState(() {
                                _isRegisterMode = !_isRegisterMode;
                                _errorText = null;
                              });
                            },
                      child: Text(
                        _isRegisterMode ? 'Login here' : 'Sign up here',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w700,
                          decoration: TextDecoration.underline,
                          decorationColor: AppColors.rosePrimaryDark,
                          color: AppColors.rosePrimaryDark,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Center(
                  child: SizedBox(
                    width: 140,
                    height: 40,
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : _submit,
                      child: Text(
                        _isSubmitting
                            ? 'PLEASE WAIT'
                            : _isRegisterMode
                            ? 'SIGN UP'
                            : 'LOGIN',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          TextButton(
            onPressed: widget.onBackToEntry,
            child: const Text('Kembali ke Scan QR'),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 4. Customer Dashboard (`NoTable Mode.png` & `HaveTable Dashboard.png`)
// ============================================================================
class LandingDashboardPreview extends StatelessWidget {
  const LandingDashboardPreview({
    super.key,
    required this.tableNumber,
    required this.loggedInEmail,
    required this.isOffline,
    required this.onTapTableBadge,
    required this.onOpenAuth,
    required this.onOpenHistory,
    required this.onLogout,
    required this.onOpenMaps,
    required this.onWriteReview,
    required this.onOrderHere,
    required this.onRetryOffline,
    this.onLongPressLogo,
  });

  final int? tableNumber;
  final String? loggedInEmail;
  final bool isOffline;
  final VoidCallback onTapTableBadge;
  final VoidCallback onOpenAuth;
  final VoidCallback onOpenHistory;
  final VoidCallback onLogout;
  final VoidCallback onOpenMaps;
  final VoidCallback onWriteReview;
  final VoidCallback onOrderHere;
  final VoidCallback onRetryOffline;
  final VoidCallback? onLongPressLogo;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                WeCafeHeader(
                  badgeMode: WeCafeHeaderBadgeMode.table,
                  tableNumber: tableNumber,
                  onTapBadge: onTapTableBadge,
                  onLongPressLogo: onLongPressLogo,
                  trailingActions: [
                    CustomerProfileMenuButton(
                      loggedInEmail: loggedInEmail,
                      onOpenAuth: onOpenAuth,
                      onOpenHistory: onOpenHistory,
                      onLogout: onLogout,
                    ),
                  ],
                ),
                if (isOffline) ...[
                  const SizedBox(height: AppSpacing.sm),
                  OfflineStatusBanner(onRetry: onRetryOffline),
                ],
                const SizedBox(height: AppSpacing.xs),
                const Text(
                  'WeCafe here!',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: AppColors.rosePrimaryDark,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                // Card 1: Intro + Real Cafe Photo
                Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'WeCafe is a comfort zone for anyone who want to chill out with some friend or WFC (Work From Cafe), with many variation of our drinks, main courses, and snacks making WeCafe a perfect spot to enjoy your time.',
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.48,
                          color: AppColors.rosePrimaryDark,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Stack(
                        children: [
                          WeCafePhotoBox(
                            imageUrl: PreviewCafeLocation.heroImageUrl,
                            fallbackIcon: Icons.local_cafe_rounded,
                            fallbackBg: AppColors.blushSoft,
                            width: double.infinity,
                            height: 174,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          Positioned.fill(
                            child: IgnorePointer(
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: <Color>[
                                      Colors.transparent,
                                      Colors.black.withValues(alpha: 0.45),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            left: 12,
                            bottom: 12,
                            right: 12,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.rosePrimary,
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.pill,
                                    ),
                                  ),
                                  child: const Text(
                                    'WeCafe • Since 2022',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.white,
                                    ),
                                  ),
                                ),
                                const Text(
                                  'Teknik Unhas',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                // Card 2: Story + Kampus Teknik Unhas Map Card + alternative link gmaps
                Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "WeCafe is already here since 2022, and keep growing 'till what we have now. Come and get the comfort zone you need around Kampus Teknik Unhas!",
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.48,
                          color: AppColors.rosePrimaryDark,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TeknikUnhasMapCard(onOpenMaps: onOpenMaps),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          GestureDetector(
                            onTap: onOpenMaps,
                            child: const Text(
                              'alternative link gmaps',
                              style: TextStyle(
                                fontSize: 12,
                                fontStyle: FontStyle.italic,
                                decoration: TextDecoration.underline,
                                decorationColor: AppColors.linkBlue,
                                color: AppColors.linkBlue,
                              ),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: onWriteReview,
                            icon: const Icon(
                              Icons.star_outline_rounded,
                              size: 16,
                            ),
                            label: const Text('Tulis Review'),
                          ),
                        ],
                      ),
                      const Divider(height: AppSpacing.lg),
                      const Text(
                        PreviewCafeLocation.address,
                        style: TextStyle(
                          fontSize: 11.5,
                          height: 1.45,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Mon–Fri 08:00 AM–10:00 PM  •  Sat–Sun 09:00 AM–11:00 PM',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.rosePrimaryDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        WeCafeBottomPillBar(
          child: ElevatedButton.icon(
            onPressed: onOrderHere,
            icon: const Icon(Icons.add_rounded, size: 22),
            label: const Text('Order here'),
          ),
        ),
      ],
    );
  }
}

class CustomerProfileMenuButton extends StatelessWidget {
  const CustomerProfileMenuButton({
    super.key,
    required this.loggedInEmail,
    required this.onOpenAuth,
    required this.onOpenHistory,
    required this.onLogout,
  });

  final String? loggedInEmail;
  final VoidCallback onOpenAuth;
  final VoidCallback onOpenHistory;
  final VoidCallback onLogout;

  void _showProfileMenu(BuildContext context) {
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Tutup menu profil',
      barrierColor: Colors.black.withValues(alpha: 0.12),
      transitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (dialogContext, _, _) => SafeArea(
        child: Align(
          alignment: Alignment.topRight,
          child: Padding(
            padding: const EdgeInsets.only(top: 68, right: AppSpacing.md),
            child: Material(
              color: AppColors.white,
              elevation: 12,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: AppColors.blushBorder),
              ),
              child: SizedBox(
                width: 220,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      leading: const Icon(
                        Icons.receipt_long_rounded,
                        color: AppColors.rosePrimaryDark,
                      ),
                      title: const Text('Histori'),
                      onTap: () {
                        Navigator.of(dialogContext).pop();
                        onOpenHistory();
                      },
                    ),
                    const Divider(height: 1, color: AppColors.blushBorder),
                    ListTile(
                      leading: const Icon(
                        Icons.logout_rounded,
                        color: AppColors.rosePrimaryDark,
                      ),
                      title: const Text('Log out'),
                      onTap: () {
                        Navigator.of(dialogContext).pop();
                        onLogout();
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).animate(curved),
          child: FadeTransition(opacity: curved, child: child),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: loggedInEmail == null
          ? onOpenAuth
          : () => _showProfileMenu(context),
      icon: Icon(
        loggedInEmail != null
            ? Icons.person_rounded
            : Icons.person_outline_rounded,
        color: AppColors.rosePrimaryDark,
        size: 22,
      ),
      tooltip: loggedInEmail ?? 'Login with email',
    );
  }
}

// ============================================================================
// 5. Menu Catalog (`HaveTable Order Menu.png`)
// ============================================================================
class TableSelectionPreview extends StatelessWidget {
  const TableSelectionPreview({
    super.key,
    required this.tables,
    required this.selectedTableId,
    required this.isOffline,
    required this.onSelectTable,
    required this.onBack,
    required this.onRetryOffline,
    this.notice,
    this.onLongPressLogo,
  });

  final List<CafeTableModel> tables;
  final int? selectedTableId;
  final bool isOffline;
  final ValueChanged<CafeTableModel> onSelectTable;
  final VoidCallback onBack;
  final VoidCallback onRetryOffline;
  final String? notice;
  final VoidCallback? onLongPressLogo;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.xs,
            AppSpacing.lg,
            0,
          ),
          child: WeCafeHeader(
            badgeMode: WeCafeHeaderBadgeMode.none,
            onBack: onBack,
            onLongPressLogo: onLongPressLogo,
          ),
        ),
        if (isOffline)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.xs,
              AppSpacing.lg,
              AppSpacing.xs,
            ),
            child: OfflineStatusBanner(onRetry: onRetryOffline),
          ),
        const WeCafeSectionTitleBar(title: 'Pilih Meja'),
        if (notice != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              0,
            ),
            child: Text(
              notice!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.cameraAlertRed,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        Expanded(
          child: tables.isEmpty
              ? EmptyErrorView.empty(
                  title: 'Tidak ada meja tersedia',
                  message: 'Belum ada data meja yang dapat dipilih.',
                  icon: Icons.table_bar_rounded,
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  itemCount: tables.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final table = tables[index];
                    final isAvailable =
                        table.status == CafeTableStatus.available;
                    final isSelected = table.id == selectedTableId;
                    final statusColor = isAvailable
                        ? Colors.green.shade700
                        : AppColors.cameraAlertRed;
                    return Material(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(18),
                      child: InkWell(
                        onTap: isAvailable ? () => onSelectTable(table) : null,
                        borderRadius: BorderRadius.circular(18),
                        child: Container(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.rosePrimary
                                  : AppColors.border,
                              width: isSelected ? 1.5 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.event_seat_rounded,
                                color: statusColor,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  'Meja ${table.tableNumber.toString().padLeft(2, '0')}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.rosePrimaryDark,
                                  ),
                                ),
                              ),
                              Text(
                                isSelected && isAvailable
                                    ? 'Dipilih'
                                    : table.status.label,
                                style: TextStyle(
                                  color: statusColor,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class MenuCatalogPreview extends StatelessWidget {
  const MenuCatalogPreview({
    super.key,
    required this.tableNumber,
    required this.categories,
    required this.selectedCategory,
    required this.searchQuery,
    required this.menus,
    required this.cart,
    required this.cartTotalCount,
    required this.cartTotalPrice,
    required this.isOffline,
    required this.onTapTableBadge,
    required this.onOpenInfo,
    required this.onOpenHistory,
    required this.onSelectCategory,
    required this.onSearchChanged,
    required this.onUpdateQuantity,
    required this.onOpenCart,
    required this.onRetryOffline,
    this.onLongPressLogo,
  });

  final int tableNumber;
  final List<String> categories;
  final String selectedCategory;
  final String searchQuery;
  final List<PreviewMenuItem> menus;
  final List<PreviewCartItem> cart;
  final int cartTotalCount;
  final int cartTotalPrice;
  final bool isOffline;
  final VoidCallback onTapTableBadge;
  final VoidCallback onOpenInfo;
  final VoidCallback onOpenHistory;
  final ValueChanged<String> onSelectCategory;
  final ValueChanged<String> onSearchChanged;
  final void Function(PreviewMenuItem menu, int delta) onUpdateQuantity;
  final VoidCallback onOpenCart;
  final VoidCallback onRetryOffline;
  final VoidCallback? onLongPressLogo;

  int _qtyFor(String menuId) {
    for (final item in cart) {
      if (item.menu.id == menuId) return item.quantity;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final normalizedQuery = searchQuery.trim().toLowerCase();
    final filteredMenus = menus.where((menu) {
      final matchesCategory = normalizedQuery.isNotEmpty
          ? true
          : menu.category == selectedCategory;
      final matchesQuery =
          normalizedQuery.isEmpty ||
          menu.name.toLowerCase().contains(normalizedQuery) ||
          menu.category.toLowerCase().contains(normalizedQuery);
      return matchesCategory && matchesQuery;
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.xs,
            AppSpacing.lg,
            0,
          ),
          child: WeCafeHeader(
            badgeMode: WeCafeHeaderBadgeMode.table,
            tableNumber: tableNumber,
            onTapBadge: onTapTableBadge,
            onLongPressLogo: onLongPressLogo,
            trailingActions: [
              IconButton(
                onPressed: onOpenInfo,
                icon: const Icon(
                  Icons.info_outline_rounded,
                  color: AppColors.rosePrimaryDark,
                  size: 20,
                ),
                tooltip: 'Info Kafe',
              ),
              IconButton(
                onPressed: onOpenHistory,
                icon: const Icon(
                  Icons.receipt_long_rounded,
                  color: AppColors.rosePrimaryDark,
                  size: 20,
                ),
                tooltip: 'Riwayat',
              ),
            ],
          ),
        ),
        if (isOffline)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.xs,
              AppSpacing.lg,
              AppSpacing.xs,
            ),
            child: OfflineStatusBanner(onRetry: onRetryOffline),
          ),
        const WeCafeSectionTitleBar(title: 'Menu'),
        Container(
          width: double.infinity,
          color: AppColors.blushCard,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: categories.map((category) {
                final isSelected = category == selectedCategory;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: GestureDetector(
                    onTap: () => onSelectCategory(category),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.blushCardStrong
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: Text(
                        category,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: isSelected
                              ? FontWeight.w800
                              : FontWeight.w700,
                          color: AppColors.rosePrimaryDark,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.sm,
          ),
          child: TextFormField(
            initialValue: searchQuery,
            onChanged: onSearchChanged,
            decoration: InputDecoration(
              hintText: 'Cari menu favorit Anda...',
              fillColor: AppColors.white,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                borderSide: const BorderSide(
                  color: AppColors.rosePrimaryDark,
                  width: 1.5,
                ),
              ),
              prefixIcon: const Icon(
                Icons.search_rounded,
                size: 18,
                color: AppColors.rosePrimaryDark,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: 9,
              ),
            ),
          ),
        ),
        Expanded(
          child: filteredMenus.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: EmptyErrorView.empty(
                    title: 'Menu Tidak Ditemukan',
                    message: 'Tidak ada menu yang cocok dengan "$searchQuery".',
                    icon: Icons.search_off_rounded,
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    0,
                    AppSpacing.lg,
                    AppSpacing.lg,
                  ),
                  itemCount: filteredMenus.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: AppSpacing.md,
                    crossAxisSpacing: AppSpacing.md,
                    mainAxisExtent: 200,
                  ),
                  itemBuilder: (context, index) {
                    final menu = filteredMenus[index];
                    final qty = _qtyFor(menu.id);
                    return _FigmaMenuCard(
                      menu: menu,
                      quantityInCart: qty,
                      onIncrement: () => onUpdateQuantity(menu, 1),
                      onDecrement: () => onUpdateQuantity(menu, -1),
                    );
                  },
                ),
        ),
        WeCafeBottomPillBar(
          child: ElevatedButton(
            onPressed: onOpenCart,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.shopping_cart_rounded, size: 19),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  cartTotalCount > 0
                      ? 'Checkout ($cartTotalCount • ${CurrencyText.format(cartTotalPrice, symbol: 'Rp. ')})'
                      : 'Checkout',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _FigmaMenuCard extends StatelessWidget {
  const _FigmaMenuCard({
    required this.menu,
    required this.quantityInCart,
    required this.onIncrement,
    required this.onDecrement,
  });

  final PreviewMenuItem menu;
  final int quantityInCart;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: quantityInCart > 0 ? AppColors.rosePrimary : AppColors.border,
          width: quantityInCart > 0 ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.rosePrimary.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                WeCafePhotoBox(
                  imageUrl: menu.imageUrl,
                  fallbackIcon: menu.icon,
                  fallbackBg: menu.swatchColor,
                  width: double.infinity,
                  height: double.infinity,
                  borderRadius: BorderRadius.circular(14),
                ),
                Positioned(
                  top: 6,
                  left: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(
                      menu.category,
                      style: const TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.rosePrimaryDark,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            menu.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: AppColors.rosePrimaryDark,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: CurrencyText(
                  menu.price,
                  symbol: 'Rp. ',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.rosePrimaryDark,
                  ),
                ),
              ),
              if (quantityInCart == 0)
                InkWell(
                  onTap: onIncrement,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.rosePrimaryDark,
                        width: 1.5,
                      ),
                    ),
                    child: const Icon(
                      Icons.add_rounded,
                      size: 15,
                      color: AppColors.rosePrimaryDark,
                    ),
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.blushSoft,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      InkWell(
                        onTap: onDecrement,
                        child: const Icon(
                          Icons.remove_rounded,
                          size: 14,
                          color: AppColors.rosePrimaryDark,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          '$quantityInCart',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.rosePrimaryDark,
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: onIncrement,
                        child: const Icon(
                          Icons.add_rounded,
                          size: 14,
                          color: AppColors.rosePrimaryDark,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 6. Your Order & Your Bill (`HaveTable Bills and Pay.png` #1)
// ============================================================================
class CartAndBillPreview extends StatelessWidget {
  const CartAndBillPreview({
    super.key,
    required this.tableNumber,
    required this.items,
    required this.totalPrice,
    required this.isOffline,
    required this.onTapTableBadge,
    required this.onBackToMenu,
    required this.onUpdateQuantity,
    required this.onUpdateNotes,
    required this.onPayNow,
    required this.onRetryOffline,
    this.onLongPressLogo,
  });

  final int tableNumber;
  final List<PreviewCartItem> items;
  final int totalPrice;
  final bool isOffline;
  final VoidCallback onTapTableBadge;
  final VoidCallback onBackToMenu;
  final void Function(PreviewMenuItem menu, int delta) onUpdateQuantity;
  final void Function(String menuId, String notes) onUpdateNotes;
  final VoidCallback onPayNow;
  final VoidCallback onRetryOffline;
  final VoidCallback? onLongPressLogo;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.xs,
            AppSpacing.lg,
            0,
          ),
          child: WeCafeHeader(
            badgeMode: WeCafeHeaderBadgeMode.table,
            tableNumber: tableNumber,
            onTapBadge: onTapTableBadge,
            onBack: onBackToMenu,
            onLongPressLogo: onLongPressLogo,
          ),
        ),
        if (isOffline)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.xs,
              AppSpacing.lg,
              AppSpacing.xs,
            ),
            child: OfflineStatusBanner(onRetry: onRetryOffline),
          ),
        const WeCafeSectionTitleBar(title: 'Your Order'),
        Expanded(
          child: DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.68,
            minChildSize: 0.4,
            maxChildSize: 0.96,
            builder: (context, scrollController) => Container(
              decoration: BoxDecoration(
                color: AppColors.blushSurface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.border),
              ),
              child: SingleChildScrollView(
                controller: scrollController,
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        key: const ValueKey('cart-sheet-handle'),
                        width: 42,
                        height: 5,
                        margin: const EdgeInsets.only(bottom: AppSpacing.lg),
                        decoration: BoxDecoration(
                          color: AppColors.blushBorderStrong,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                      ),
                    ),
                    if (items.isEmpty)
                      EmptyErrorView.empty(
                        title: 'Keranjang Masih Kosong',
                        message: 'Tambahkan menu favorit Anda terlebih dahulu.',
                        icon: Icons.shopping_cart_outlined,
                        actionLabel: 'Lihat Menu',
                        onAction: onBackToMenu,
                      )
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ...items.map((item) {
                            return Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.md,
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(AppSpacing.md),
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        WeCafePhotoBox(
                                          imageUrl: item.menu.imageUrl,
                                          fallbackIcon: item.menu.icon,
                                          fallbackBg: item.menu.swatchColor,
                                          width: 64,
                                          height: 54,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          fallbackIconSize: 26,
                                        ),
                                        const SizedBox(width: AppSpacing.md),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                item.menu.name,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 13.5,
                                                  fontWeight: FontWeight.w800,
                                                  color:
                                                      AppColors.rosePrimaryDark,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              CurrencyText(
                                                item.menu.price,
                                                symbol: 'Rp. ',
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                  color:
                                                      AppColors.rosePrimaryDark,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.blushBg,
                                            borderRadius: BorderRadius.circular(
                                              AppRadius.pill,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              InkWell(
                                                onTap: () => onUpdateQuantity(
                                                  item.menu,
                                                  -1,
                                                ),
                                                child: const Icon(
                                                  Icons.remove_rounded,
                                                  size: 16,
                                                  color:
                                                      AppColors.rosePrimaryDark,
                                                ),
                                              ),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                    ),
                                                child: Text(
                                                  '${item.quantity}',
                                                  style: const TextStyle(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w800,
                                                    color: AppColors
                                                        .rosePrimaryDark,
                                                  ),
                                                ),
                                              ),
                                              InkWell(
                                                onTap: () => onUpdateQuantity(
                                                  item.menu,
                                                  1,
                                                ),
                                                child: const Icon(
                                                  Icons.add_rounded,
                                                  size: 16,
                                                  color:
                                                      AppColors.rosePrimaryDark,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: AppSpacing.sm),
                                    TextFormField(
                                      key: ValueKey(
                                        'cart-note-${item.menu.id}',
                                      ),
                                      initialValue: item.notes,
                                      onChanged: (val) =>
                                          onUpdateNotes(item.menu.id, val),
                                      style: const TextStyle(fontSize: 12),
                                      decoration: InputDecoration(
                                        hintText:
                                            'Catatan opsional (mis. Less ice)',
                                        fillColor: AppColors.blushSurface,
                                        prefixIcon: const Icon(
                                          Icons.edit_note_rounded,
                                          size: 17,
                                          color: AppColors.rosePrimaryDark,
                                        ),
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 8,
                                            ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            AppRadius.md,
                                          ),
                                          borderSide: const BorderSide(
                                            color: AppColors.border,
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            AppRadius.md,
                                          ),
                                          borderSide: const BorderSide(
                                            color: AppColors.rosePrimaryDark,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                          const SizedBox(height: AppSpacing.xs),
                          Container(
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Your Bill',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.rosePrimaryDark,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                ...items.map((item) {
                                  final lineTotal =
                                      item.menu.price * item.quantity;
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          flex: 4,
                                          child: Text(
                                            item.menu.name,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.rosePrimaryDark,
                                            ),
                                          ),
                                        ),
                                        SizedBox(
                                          width: 38,
                                          child: Text(
                                            '${item.quantity}pcs',
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                              fontSize: 11.5,
                                              color: AppColors.rosePrimaryDark,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          flex: 2,
                                          child: Text(
                                            '*${CurrencyText.format(item.menu.price, symbol: '')}',
                                            textAlign: TextAlign.right,
                                            style: const TextStyle(
                                              fontSize: 11.5,
                                              color: AppColors.rosePrimaryDark,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          flex: 3,
                                          child: CurrencyText(
                                            lineTotal,
                                            symbol: 'Rp. ',
                                            textAlign: TextAlign.right,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.rosePrimaryDark,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }),
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 8),
                                  child: Divider(
                                    color: AppColors.cameraAlertRed,
                                    thickness: 1.5,
                                  ),
                                ),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'TOTAL',
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w900,
                                        color: AppColors.rosePrimaryDark,
                                      ),
                                    ),
                                    CurrencyText(
                                      totalPrice,
                                      symbol: 'Rp.',
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w900,
                                        color: AppColors.rosePrimaryDark,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (items.isNotEmpty)
          WeCafeBottomPillBar(
            child: ElevatedButton(
              onPressed: onPayNow,
              child: const Text('PAY NOW'),
            ),
          ),
      ],
    );
  }
}

// ============================================================================
// 7. Payment (`HaveTable Bills and Pay.png` #3)
// ============================================================================
class PaymentPreview extends StatefulWidget {
  const PaymentPreview({
    super.key,
    required this.tableNumber,
    required this.paymentMethod,
    required this.totalPrice,
    required this.itemCount,
    required this.isOffline,
    required this.isSubmitting,
    required this.onTapTableBadge,
    required this.onBackToCart,
    required this.onSwitchMethod,
    required this.onConfirmPayment,
    required this.onRetryOffline,
    this.onLongPressLogo,
  });

  final int tableNumber;
  final String paymentMethod;
  final int totalPrice;
  final int itemCount;
  final bool isOffline;
  final bool isSubmitting;
  final VoidCallback onTapTableBadge;
  final VoidCallback onBackToCart;
  final ValueChanged<String> onSwitchMethod;
  final VoidCallback onConfirmPayment;
  final VoidCallback onRetryOffline;
  final VoidCallback? onLongPressLogo;

  @override
  State<PaymentPreview> createState() => _PaymentPreviewState();
}

class _PaymentPreviewState extends State<PaymentPreview> {
  bool _isScanningQris = false;
  String? _qrisScanError;

  void _startQrisScan() {
    setState(() {
      _isScanningQris = true;
      _qrisScanError = null;
    });
  }

  bool _handleQrisPayload(String value) {
    if (!isQrisPaymentPayload(value)) {
      setState(() {
        _qrisScanError = 'QR tidak valid. Pindai kode QRIS pembayaran.';
      });
      return false;
    }

    setState(() {
      _isScanningQris = false;
      _qrisScanError = null;
    });
    widget.onConfirmPayment();
    return true;
  }

  @override
  Widget build(BuildContext context) {
    if (_isScanningQris) {
      return QrCameraScannerPreview(
        title: 'Pindai QRIS Pembayaran',
        instruction: 'Pesanan dikirim ke kasir dan pembayaran tetap menunggu verifikasi.',
        errorMessage: _qrisScanError,
        onClose: () => setState(() => _isScanningQris = false),
        onScan: _handleQrisPayload,
      );
    }

    final tableNumber = widget.tableNumber;
    final paymentMethod = widget.paymentMethod;
    final totalPrice = widget.totalPrice;
    final itemCount = widget.itemCount;
    final isOffline = widget.isOffline;
    final isSubmitting = widget.isSubmitting;
    final onTapTableBadge = widget.onTapTableBadge;
    final onBackToCart = widget.onBackToCart;
    final onSwitchMethod = widget.onSwitchMethod;
    final onConfirmPayment = widget.onConfirmPayment;
    final onRetryOffline = widget.onRetryOffline;
    final onLongPressLogo = widget.onLongPressLogo;
    final isQris = paymentMethod.toLowerCase() == 'qris';

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.xs,
            AppSpacing.lg,
            0,
          ),
          child: WeCafeHeader(
            badgeMode: WeCafeHeaderBadgeMode.table,
            tableNumber: tableNumber,
            onTapBadge: onTapTableBadge,
            onBack: onBackToCart,
            onLongPressLogo: onLongPressLogo,
          ),
        ),
        if (isOffline)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.xs,
              AppSpacing.lg,
              AppSpacing.xs,
            ),
            child: OfflineStatusBanner(onRetry: onRetryOffline),
          ),
        const WeCafeSectionTitleBar(title: 'Payment'),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.blushSoft,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _PayMethodToggle(
                          label: 'Qris',
                          selected: isQris,
                          onTap: () => onSwitchMethod('Qris'),
                        ),
                        const SizedBox(width: 4),
                        _PayMethodToggle(
                          label: 'Cash',
                          selected: !isQris,
                          onTap: () => onSwitchMethod('Cash'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: isQris
                      ? InkWell(
                          onTap: _startQrisScan,
                          borderRadius: BorderRadius.circular(18),
                          child: AspectRatio(
                            aspectRatio: 1,
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: <Color>[
                                    Color(0xFF1F242D),
                                    Color(0xFF2D3442),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Positioned.fill(
                                    child: Padding(
                                      padding: const EdgeInsets.all(20),
                                      child: CustomPaint(
                                        painter: ViewfinderCornerPainter(),
                                      ),
                                    ),
                                  ),
                                  Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(14),
                                        decoration: BoxDecoration(
                                          color: AppColors.white.withValues(
                                            alpha: 0.12,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            18,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.qr_code_2_rounded,
                                          size: 64,
                                          color: AppColors.white,
                                        ),
                                      ),
                                      const SizedBox(height: AppSpacing.md),
                                      const Text(
                                        'Scan QRIS Pembayaran',
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.white,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Pindai QRIS. Pembayaran akan menunggu verifikasi kasir.',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: AppColors.white.withValues(
                                            alpha: 0.78,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      : Column(
                          children: [
                            Container(
                              width: 72,
                              height: 72,
                              decoration: const BoxDecoration(
                                color: AppColors.blushSoft,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.payments_outlined,
                                size: 36,
                                color: AppColors.rosePrimaryDark,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            const Text(
                              'Bayar Tunai (Cash) ke Kasir',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppColors.rosePrimaryDark,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              'Kirim pesanan Meja #${tableNumber.toString().padLeft(2, '0')} ($itemCount item) lalu lakukan pembayaran di meja kasir.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Your Bill',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          color: AppColors.rosePrimaryDark,
                        ),
                      ),
                      CurrencyText(
                        totalPrice,
                        symbol: 'Rp.',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.rosePrimaryDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        WeCafeBottomPillBar(
          child: ElevatedButton.icon(
            onPressed: isSubmitting
                ? null
                : isQris
                ? _startQrisScan
                : onConfirmPayment,
            icon: isSubmitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check_circle_outline_rounded, size: 19),
            label: Text(
              isSubmitting
                  ? 'Mengirim pesanan...'
                  : 'Kirim Pesanan ($paymentMethod)',
            ),
          ),
        ),
      ],
    );
  }
}

class _PayMethodToggle extends StatelessWidget {
  const _PayMethodToggle({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.rosePrimary : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: selected ? AppColors.white : AppColors.rosePrimaryDark,
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// 8. Customer Order Status & History (Clean Customer View)
// ============================================================================
class CustomerOrderStatusPreview extends StatelessWidget {
  const CustomerOrderStatusPreview({
    super.key,
    required this.order,
    required this.isOffline,
    required this.onTapTableBadge,
    required this.onOrderMore,
    required this.onViewHistory,
    required this.onRetryOffline,
    this.onLongPressLogo,
  });

  final PreviewOrderModel order;
  final bool isOffline;
  final VoidCallback onTapTableBadge;
  final VoidCallback onOrderMore;
  final VoidCallback onViewHistory;
  final VoidCallback onRetryOffline;
  final VoidCallback? onLongPressLogo;

  int get _stageIndex {
    if (order.kitchenCompleted) {
      return 2;
    }
    if (order.isPaid || order.status.toLowerCase() == 'preparing') {
      return 1;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    const stageLabels = <String>[
      'Menunggu Kasir',
      'Diproses Dapur',
      'Siap Diambil',
    ];

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.xs,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                WeCafeHeader(
                  badgeMode: WeCafeHeaderBadgeMode.table,
                  tableNumber: order.tableNumber > 0 ? order.tableNumber : null,
                  onTapBadge: onTapTableBadge,
                  onLongPressLogo: onLongPressLogo,
                  trailingActions: [
                    IconButton(
                      onPressed: onViewHistory,
                      icon: const Icon(
                        Icons.receipt_long_rounded,
                        color: AppColors.rosePrimaryDark,
                      ),
                    ),
                  ],
                ),
                if (isOffline) ...[
                  const SizedBox(height: AppSpacing.sm),
                  OfflineStatusBanner(onRetry: onRetryOffline),
                ],
                const SizedBox(height: AppSpacing.xs),
                const Text(
                  'Order Status',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                    color: AppColors.rosePrimaryDark,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'TABLE ${order.paddedTable}',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.rosePrimaryDark,
                                ),
                              ),
                              Text(
                                '${order.paymentMethod} • ${order.isPaid ? 'Pembayaran Lunas' : 'Menunggu Pembayaran'}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                          StatusBadge(status: order.status),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: List.generate(stageLabels.length, (index) {
                          final completed = _stageIndex >= index;
                          return Expanded(
                            child: Column(
                              children: [
                                Container(
                                  height: 6,
                                  margin: EdgeInsets.only(
                                    right: index < stageLabels.length - 1
                                        ? 6
                                        : 0,
                                  ),
                                  decoration: BoxDecoration(
                                    color: completed
                                        ? AppColors.rosePrimary
                                        : AppColors.blushSoft,
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.pill,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  stageLabels[index],
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: completed
                                        ? FontWeight.w800
                                        : FontWeight.w500,
                                    color: completed
                                        ? AppColors.rosePrimaryDark
                                        : AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ),
                      const Divider(height: AppSpacing.xl),
                      ...order.items.map(
                        (line) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${line.quantity}x ${line.menuName}',
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  CurrencyText(
                                    line.price * line.quantity,
                                    symbol: 'Rp. ',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.rosePrimaryDark,
                                    ),
                                  ),
                                ],
                              ),
                              if (line.notes.isNotEmpty)
                                Text(
                                  'Catatan: ${line.notes}',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontStyle: FontStyle.italic,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const Divider(height: AppSpacing.xl),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'TOTAL',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppColors.rosePrimaryDark,
                            ),
                          ),
                          CurrencyText(
                            order.totalPrice,
                            symbol: 'Rp.',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                              color: AppColors.rosePrimaryDark,
                            ),
                          ),
                        ],
                      ),
                      if (order.kitchenCompleted) ...[
                        const SizedBox(height: AppSpacing.md),
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            color: AppColors.statusPaidBg,
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                            border: Border.all(
                              color: AppColors.statusPaidBorder,
                            ),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.check_circle_rounded,
                                color: AppColors.statusPaidText,
                                size: 20,
                              ),
                              SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  'Pesanan kamu sudah siap! Silakan ambil di konter.',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.statusPaidText,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        WeCafeBottomPillBar(
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onViewHistory,
                  child: const Text('History'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: onOrderMore,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Order More'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class CustomerOrderHistoryPreview extends StatelessWidget {
  const CustomerOrderHistoryPreview({
    super.key,
    required this.tableNumber,
    required this.orders,
    required this.isLoading,
    required this.errorMessage,
    required this.isOffline,
    required this.onTapTableBadge,
    required this.onBack,
    required this.onSelectOrder,
    required this.onRefresh,
    required this.onRetryOffline,
    this.onLongPressLogo,
  });

  final int? tableNumber;
  final List<PreviewOrderModel> orders;
  final bool isLoading;
  final String? errorMessage;
  final bool isOffline;
  final VoidCallback onTapTableBadge;
  final VoidCallback onBack;
  final ValueChanged<String> onSelectOrder;
  final Future<void> Function() onRefresh;
  final VoidCallback onRetryOffline;
  final VoidCallback? onLongPressLogo;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.xs,
          AppSpacing.lg,
          AppSpacing.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            WeCafeHeader(
              badgeMode: WeCafeHeaderBadgeMode.table,
              tableNumber: tableNumber,
              onTapBadge: onTapTableBadge,
              onBack: onBack,
              onLongPressLogo: onLongPressLogo,
            ),
            if (isOffline) ...[
              const SizedBox(height: AppSpacing.sm),
              OfflineStatusBanner(onRetry: onRetryOffline),
            ],
            const SizedBox(height: AppSpacing.xs),
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Order History',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w900,
                      color: AppColors.rosePrimaryDark,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Muat ulang riwayat',
                    onPressed: onRefresh,
                    icon: const Icon(Icons.refresh_rounded),
                  ),
                ],
              ),
            ),
            if (errorMessage != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.cameraAlertRed),
              ),
            ],
            if (isLoading && orders.isEmpty)
              const Padding(
                padding: EdgeInsets.all(AppSpacing.xl),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (orders.isEmpty)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Text(
                  errorMessage == null
                      ? 'Belum ada riwayat pesanan untuk akun ini.'
                      : 'Riwayat pesanan belum dapat ditampilkan.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              )
            else ...[
              if (isLoading) const LinearProgressIndicator(minHeight: 2),
              const SizedBox(height: AppSpacing.md),
              ...orders.map((order) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: InkWell(
                    onTap: () => onSelectOrder(order.id),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                order.tableNumber > 0
                                    ? 'Meja #${order.paddedTable}'
                                    : 'Meja belum ditentukan',
                                style: const TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.rosePrimaryDark,
                                ),
                              ),
                              StatusBadge(status: order.status, compact: true),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${order.createdAtLabel} • ${order.paymentMethod}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const Divider(height: AppSpacing.lg),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${order.items.length} menu',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              CurrencyText(
                                order.totalPrice,
                                symbol: 'Rp. ',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.rosePrimaryDark,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }
}
