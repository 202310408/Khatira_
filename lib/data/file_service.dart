import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';

import '../core/app_exception.dart';

/// حفظ الملفات على الجهاز واختيارها منه.
abstract final class FileService {
  /// يعيد true إذا حُفظ الملف، و false إذا ألغت المستخدمة العملية.
  /// في المتصفح ينزل الملف مباشرة إلى مجلد التنزيلات.
  static Future<bool> save({
    required String name,
    required Uint8List bytes,
    required String mimeType,
  }) async {
    try {
      final saved = await FilePicker.saveFile(
        fileName: name,
        bytes: bytes,
        mimeType: mimeType,
      );
      return kIsWeb || saved != null;
    } catch (_) {
      throw const AppException('تعذر حفظ الملف على الجهاز');
    }
  }

  /// يعيد محتوى ملف النسخة، أو null إذا لم يُختر ملف.
  static Future<Uint8List?> pickBackup() async {
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['zip'],
      );
      return await file?.readAsBytes();
    } catch (_) {
      throw const AppException('تعذر فتح الملف');
    }
  }

  /// يحوّل عنوان الملاحظة إلى اسم ملف مقبول.
  static String safeName(String title) {
    final name = title.replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1F.]'), ' ').trim();
    if (name.isEmpty) return 'note';
    return name.length > 60 ? name.substring(0, 60).trim() : name;
  }
}
