import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import '../core/app_exception.dart';
import 'models.dart';

/// محتوى النسخة الاحتياطية.
class BackupData {
  const BackupData({
    required this.notes,
    required this.folders,
    required this.templates,
    required this.settings,
    required this.images,
  });

  final List<Note> notes;
  final List<NoteFolder> folders;
  final List<NoteTemplate> templates;
  final Map<String, dynamic> settings;

  /// الصور، ومفتاح كل صورة معرّفها.
  final Map<String, Uint8List> images;
}

/// يحوّل البيانات إلى ملف مضغوط ويقرؤها منه.
///
/// بداخل الملف: data.json وفيه النصوص، ومجلد images وفيه الصور.
abstract final class BackupCodec {
  static const _app = 'khatira';
  static const _version = 1;
  static const _dataFile = 'data.json';
  static const _imagesFolder = 'images/';

  static Uint8List encode(BackupData data) {
    final json = jsonEncode({
      'app': _app,
      'version': _version,
      'notes': [for (final note in data.notes) note.toMap()],
      'folders': [for (final folder in data.folders) folder.toMap()],
      'templates': [for (final item in data.templates) item.toMap()],
      'settings': data.settings,
    });
    final archive = Archive()
      ..addFile(ArchiveFile.bytes(_dataFile, utf8.encode(json)));
    for (final MapEntry(key: id, value: bytes) in data.images.entries) {
      archive.addFile(ArchiveFile.bytes('$_imagesFolder$id', bytes));
    }
    return Uint8List.fromList(ZipEncoder().encode(archive));
  }

  /// يرمي [AppException] إذا لم يكن الملف نسخة صالحة من التطبيق.
  static BackupData decode(Uint8List bytes) {
    try {
      final archive = ZipDecoder().decodeBytes(bytes);
      final file = archive.findFile(_dataFile);
      if (file == null) throw const FormatException('no data');

      final map = jsonDecode(utf8.decode(_bytes(file))) as Map<String, dynamic>;
      if (map['app'] != _app) throw const FormatException('other app');
      if ((map['version'] as int) > _version) {
        throw const AppException('هذه النسخة من إصدار أحدث من التطبيق');
      }

      final notes = _list(map['notes']).map(Note.fromMap).toList();
      return BackupData(
        notes: notes,
        folders: _list(map['folders']).map(NoteFolder.fromMap).toList(),
        templates: _list(map['templates']).map(NoteTemplate.fromMap).toList(),
        settings: Map<String, dynamic>.from(map['settings'] as Map),
        images: {
          for (final note in notes)
            for (final item in note.media)
              if (archive.findFile('$_imagesFolder${item.id}')
                  case final image?)
                item.id: _bytes(image),
        },
      );
    } on AppException {
      rethrow;
    } catch (_) {
      throw const AppException('هذا الملف ليس نسخة احتياطية صالحة');
    }
  }

  static Uint8List _bytes(ArchiveFile file) =>
      Uint8List.fromList(file.content);

  static List<Map<String, dynamic>> _list(Object? value) => [
        for (final item in value as List)
          Map<String, dynamic>.from(item as Map),
      ];
}
