import 'dart:typed_data';

/// أقسام التخزين. كل قسم صندوق مستقل في قاعدة البيانات.
enum StorageTable { notes, folders, templates, settings }

/// ما يحتاجه التطبيق من أي قاعدة بيانات.
///
/// الشاشات و AppStore لا يعرفان نوع القاعدة، فيمكن استبدال Hive بغيرها
/// بكتابة صنف جديد يطبق هذه الدوال فقط.
abstract interface class NotesStorage {
  List<Map<String, dynamic>> readAll(StorageTable table);
  Future<void> put(StorageTable table, String id, Map<String, dynamic> value);
  Future<void> remove(StorageTable table, String id);

  /// معرّفات الصور المخزنة.
  Iterable<String> get imageIds;
  Future<Uint8List?> readImage(String id);
  Future<void> saveImage(String id, Uint8List bytes);
  Future<void> deleteImages(Iterable<String> ids);
}

/// تخزين مؤقت في الذاكرة، نستخدمه في الاختبارات.
class MemoryStorage implements NotesStorage {
  final _tables = {
    for (final table in StorageTable.values)
      table: <String, Map<String, dynamic>>{},
  };
  final _images = <String, Uint8List>{};

  /// لمحاكاة فشل الحفظ في الاختبارات.
  bool failWrites = false;

  void _guard() {
    if (failWrites) throw StateError('write failed');
  }

  @override
  List<Map<String, dynamic>> readAll(StorageTable table) =>
      _tables[table]!.values.toList();

  @override
  Future<void> put(
    StorageTable table,
    String id,
    Map<String, dynamic> value,
  ) async {
    _guard();
    _tables[table]![id] = value;
  }

  @override
  Future<void> remove(StorageTable table, String id) async {
    _guard();
    _tables[table]!.remove(id);
  }

  @override
  Iterable<String> get imageIds => _images.keys;

  @override
  Future<Uint8List?> readImage(String id) async => _images[id];

  @override
  Future<void> saveImage(String id, Uint8List bytes) async {
    _guard();
    _images[id] = bytes;
  }

  @override
  Future<void> deleteImages(Iterable<String> ids) async {
    _guard();
    ids.toList().forEach(_images.remove);
  }
}
