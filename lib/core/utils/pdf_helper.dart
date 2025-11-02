import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:palmers/core/utils/app_logger.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:open_filex/open_filex.dart';

class PdfHelper {
  static const String _logTag = 'PdfHelper';

  static Future<String?> savePdfToFile(
    List<int> pdfBytes, {
    String? filename,
    String? directory,
  }) async {
    try {
      final name =
          filename ?? 'document_${DateTime.now().millisecondsSinceEpoch}.pdf';

      final finalName = name.endsWith('.pdf') ? name : '$name.pdf';

      Directory targetDir;
      if (directory != null) {
        targetDir = Directory(directory);
      } else {
        targetDir = await getApplicationDocumentsDirectory();
      }

      if (!(await targetDir.exists())) {
        await targetDir.create(recursive: true);
      }

      final file = File('${targetDir.path}/$finalName');
      await file.writeAsBytes(pdfBytes);

      if (kDebugMode) {
        AppLogger.info('$_logTag: PDF saved to: ${file.path}');
      }

      return file.path;
    } catch (e) {
      if (kDebugMode) {
        AppLogger.info('$_logTag: Error saving PDF: $e');
      }
      return null;
    }
  }

  static Future<bool> openPdfFile(String filePath) async {
    try {
      final file = File(filePath);
      if (!(await file.exists())) {
        if (kDebugMode) {
          AppLogger.info('$_logTag: File tidak ditemukan: $filePath');
        }
        return false;
      }

      final result = await OpenFilex.open(filePath);

      if (kDebugMode) {
        AppLogger.info('$_logTag: OpenFilex result: ${result.message}');
      }

      return true;
    } catch (e) {
      if (kDebugMode) {
        AppLogger.info('$_logTag: Error opening PDF with OpenFilex: $e');
      }
      return false;
    }
  }

  static Future<bool> sharePdfFile(
    String filePath, {
    String? title,
    String? subject,
  }) async {
    try {
      final file = File(filePath);
      if (!(await file.exists())) {
        if (kDebugMode) {
          AppLogger.info(
            '$_logTag: File tidak ditemukan untuk sharing: $filePath',
          );
        }
        return false;
      }

      final xFile = XFile(filePath);
      await Share.shareXFiles(
        [xFile],
        text: title ?? 'Laporan PDF',
        subject: subject,
      );

      return true;
    } catch (e) {
      if (kDebugMode) {
        AppLogger.info('$_logTag: Error sharing PDF: $e');
      }
      return false;
    }
  }

  static Future<PdfOperationResult> saveAndHandlePdf(
    List<int> pdfBytes, {
    String? filename,
    String? title,
    PdfOpenMode openMode = PdfOpenMode.share,
  }) async {
    try {
      final filePath = await savePdfToFile(pdfBytes, filename: filename);

      if (filePath == null) {
        return PdfOperationResult(
          success: false,
          message: 'Gagal menyimpan file PDF',
        );
      }

      bool operationSuccess = false;
      String message = '';

      switch (openMode) {
        case PdfOpenMode.open:
          operationSuccess = await openPdfFile(filePath);
          message = operationSuccess
              ? 'PDF berhasil disimpan dan dibuka'
              : 'PDF tersimpan di aplikasi. Silakan buka melalui file manager.';
          break;

        case PdfOpenMode.share:
          operationSuccess = await sharePdfFile(
            filePath,
            title: title ?? 'Laporan PDF',
          );
          message = operationSuccess
              ? 'PDF berhasil disimpan dan dibagikan'
              : 'PDF tersimpan di aplikasi. Silakan akses melalui file manager.';
          break;

        case PdfOpenMode.saveOnly:
          operationSuccess = true;
          message = 'PDF berhasil disimpan di direktori aplikasi';
          break;

        case PdfOpenMode.openOrShare:
          if (Platform.isAndroid) {
            operationSuccess = await sharePdfFile(
              filePath,
              title: title ?? 'Laporan PDF',
            );
            message = operationSuccess
                ? 'PDF berhasil disimpan dan dibagikan'
                : 'PDF tersimpan di aplikasi. Silakan akses melalui file manager.';
          } else {
            operationSuccess = await openPdfFile(filePath);
            if (!operationSuccess) {
              operationSuccess = await sharePdfFile(
                filePath,
                title: title ?? 'Laporan PDF',
              );
              message = operationSuccess
                  ? 'PDF berhasil disimpan dan dibagikan'
                  : 'PDF tersimpan tetapi gagal dibuka/dibagikan';
            } else {
              message = 'PDF berhasil disimpan dan dibuka';
            }
          }
          break;
      }

      return PdfOperationResult(
        success: true,
        message: message,
        filePath: filePath,
        operationSuccess: operationSuccess,
      );
    } catch (e) {
      if (kDebugMode) {
        AppLogger.info('$_logTag: Error in saveAndHandlePdf: $e');
      }
      return PdfOperationResult(
        success: false,
        message: 'Terjadi kesalahan saat memproses PDF: ${e.toString()}',
      );
    }
  }

  static Future<bool> _requestStoragePermission() async {
    if (!Platform.isAndroid) return true;

    try {
      final status = await Permission.storage.status;
      if (status.isGranted) return true;

      if (status.isDenied) {
        final result = await Permission.storage.request();
        return result.isGranted;
      }

      return false;
    } catch (e) {
      if (kDebugMode) {
        AppLogger.info('$_logTag: Error requesting storage permission: $e');
      }
      return false;
    }
  }

  static String generateExportFilename({
    String prefix = 'laporan',
    String suffix = '',
    DateTime? timestamp,
  }) {
    final time = timestamp ?? DateTime.now();
    final timeStr =
        '${time.year}${time.month.toString().padLeft(2, '0')}${time.day.toString().padLeft(2, '0')}_${time.hour.toString().padLeft(2, '0')}${time.minute.toString().padLeft(2, '0')}';

    final parts = [prefix, timeStr, suffix].where((s) => s.isNotEmpty);
    return '${parts.join('_')}.pdf';
  }
}

enum PdfOpenMode { open, share, saveOnly, openOrShare }

class PdfOperationResult {
  final bool success;
  final String message;
  final String? filePath;
  final bool? operationSuccess;

  const PdfOperationResult({
    required this.success,
    required this.message,
    this.filePath,
    this.operationSuccess,
  });

  bool get canRetryOpen =>
      success && filePath != null && !(operationSuccess ?? true);

  @override
  String toString() {
    return 'PdfOperationResult(success: $success, message: $message, filePath: $filePath, operationSuccess: $operationSuccess)';
  }
}
