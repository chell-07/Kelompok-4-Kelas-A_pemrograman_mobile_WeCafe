import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/models/cafe_table_model.dart';
import '../../core/models/table_qr_payload.dart';
import '../app_theme.dart';
import '../widgets/empty_error_view.dart';
import 'shared_preview_widgets.dart';

class TableQrGeneratorPreview extends StatefulWidget {
  const TableQrGeneratorPreview({
    super.key,
    required this.tables,
    required this.isOffline,
    required this.onBack,
    required this.onRetry,
    this.onLongPressLogo,
  });

  final List<CafeTableModel> tables;
  final bool isOffline;
  final VoidCallback onBack;
  final VoidCallback onRetry;
  final VoidCallback? onLongPressLogo;

  @override
  State<TableQrGeneratorPreview> createState() =>
      _TableQrGeneratorPreviewState();
}

class _TableQrGeneratorPreviewState extends State<TableQrGeneratorPreview> {
  final Map<int, GlobalKey> _qrKeys = {};
  final Set<int> _exportingTableIds = {};

  Future<void> _exportQrAsPng(CafeTableModel table) async {
    if (_exportingTableIds.contains(table.id)) return;
    setState(() => _exportingTableIds.add(table.id));

    ui.Image? image;
    try {
      final renderContext = _qrKeys[table.id]?.currentContext;
      final renderObject = renderContext?.findRenderObject();
      if (renderObject is! RenderRepaintBoundary) {
        throw StateError('Kartu QR meja belum siap diekspor.');
      }

      image = await renderObject.toImage(pixelRatio: 3);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        throw StateError('Gambar PNG QR meja tidak dapat dibuat.');
      }

      final temporaryDirectory = await getTemporaryDirectory();
      final file = File(
        '${temporaryDirectory.path}${Platform.pathSeparator}'
        'QR_Meja_${table.tableNumber}.png',
      );
      await file.writeAsBytes(
        byteData.buffer.asUint8List(
          byteData.offsetInBytes,
          byteData.lengthInBytes,
        ),
        flush: true,
      );

      final result = await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: 'QR Code Meja ${table.tableNumber}',
        ),
      );
      if (mounted && result.status == ShareResultStatus.unavailable) {
        _showExportFeedback('PNG dibuat, tetapi menu berbagi tidak tersedia.');
      }
    } on FileSystemException catch (error) {
      _showExportFeedback('Gagal menyimpan PNG QR: ${error.message}');
    } on PlatformException catch (error) {
      _showExportFeedback('Gagal membagikan PNG QR: ${error.message}');
    } on MissingPluginException catch (error) {
      _showExportFeedback('Fitur berbagi tidak tersedia: ${error.message}');
    } on StateError catch (error) {
      _showExportFeedback(error.message);
    } finally {
      image?.dispose();
      if (mounted) setState(() => _exportingTableIds.remove(table.id));
    }
  }

  void _showExportFeedback(String message) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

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
            badgeMode: WeCafeHeaderBadgeMode.admin,
            onLongPressLogo: widget.onLongPressLogo,
            trailingActions: [
              IconButton(
                onPressed: widget.onBack,
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: AppColors.rosePrimaryDark,
                ),
                tooltip: 'Kembali ke dashboard admin',
              ),
            ],
          ),
        ),
        if (widget.isOffline)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: OfflineStatusBanner(onRetry: widget.onRetry),
          ),
        Expanded(
          child: widget.tables.isEmpty
              ? EmptyErrorView.empty(
                  title: 'Belum ada meja',
                  message: 'Tambahkan data meja sebelum membuat QR.',
                  icon: Icons.table_restaurant_rounded,
                  actionLabel: 'Muat ulang',
                  onAction: widget.onRetry,
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 340,
                    mainAxisExtent: 390,
                    crossAxisSpacing: AppSpacing.md,
                    mainAxisSpacing: AppSpacing.md,
                  ),
                  itemCount: widget.tables.length,
                  itemBuilder: (context, index) {
                    final table = widget.tables[index];
                    final qrKey = _qrKeys.putIfAbsent(table.id, GlobalKey.new);
                    final isExporting = _exportingTableIds.contains(table.id);

                    return Card(
                      color: AppColors.white,
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          children: [
                            Expanded(
                              child: Center(
                                child: RepaintBoundary(
                                  key: qrKey,
                                  child: Container(
                                    color: Colors.white,
                                    padding: const EdgeInsets.all(
                                      AppSpacing.md,
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'MEJA ${table.tableNumber}',
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.rosePrimaryDark,
                                          ),
                                        ),
                                        const SizedBox(height: AppSpacing.sm),
                                        QrImageView(
                                          data: TableQrPayload(
                                            tableId: table.id,
                                            tableNumber: table.tableNumber,
                                          ).toQrValue(),
                                          version: QrVersions.auto,
                                          size: 190,
                                          backgroundColor: Colors.white,
                                          errorCorrectionLevel:
                                              QrErrorCorrectLevel.H,
                                        ),
                                        const SizedBox(height: AppSpacing.xs),
                                        const Text(
                                          'Scan untuk memesan',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: isExporting
                                    ? null
                                    : () => _exportQrAsPng(table),
                                icon: isExporting
                                    ? const SizedBox.square(
                                        dimension: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(Icons.download_rounded),
                                label: Text(
                                  isExporting ? 'Menyiapkan PNG' : 'Ekspor PNG',
                                ),
                              ),
                            ),
                          ],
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
