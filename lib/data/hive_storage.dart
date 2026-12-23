import 'dart:typed_data';

import 'package:hive_ce_flutter/hive_flutter.dart';

import 'notes_storage.dart';

/// التخزين الدائم على الجهاز باستخدام Hive.
class HiveStorage implements NotesStorage {
  HiveStorage._(this._boxes, this._images);

  final Map<StorageTable, Box<Map<dynamic, dynamic>>> _boxes;

  /// صندوق كسول: يقرأ الصورة عند عرضها فقط، فلا تمتلئ الذاكرة.
  final LazyBox<Uint8List> _images;

  static Future<HiveStorage> open() async {
    await Hive.initFlutter('khatira');
    return HiveStorage._(
      {
        for (final table in StorageTable.values)
          table: await Hive.openBox<Map<dynamic, dynamic>>(table.name),
      },
      await Hive.openLazyBox<Uint8List>('images'),
    );
  }

  @override
  List<Map<String, dynamic>> readAll(StorageTable table) => [
        for (final value in _boxes[table]!.values)
          Map<String, dynamic>.from(value),
      ];

  @override
  Future<void> put(
    StorageTable table,
    String id,
    Map<String, dynamic> value,
  ) =>
      _boxes[table]!.put(id, value);

  @override
  Future<void> remove(StorageTable table, String id) =>
      _boxes[table]!.delete(id);

  @override
  Iterable<String> get imageIds => _images.keys.cast<String>();

  @override
  Future<Uint8List?> readImage(String id) => _images.get(id);

  @override
  Future<void> saveImage(String id, Uint8List bytes) => _images.put(id, bytes);

  @override
  Future<void> deleteImages(Iterable<String> ids) =>
      _images.deleteAll(ids.toList());
}
