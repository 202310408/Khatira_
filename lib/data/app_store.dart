import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../core/theme/app_palette.dart';
import '../core/validators.dart';
import 'backup_codec.dart';
import 'models.dart';
import 'notes_storage.dart';
import 'pin_vault.dart';
import 'sample_data.dart';

enum SaveStatus { saved, saving, failed }

/// حالة التطبيق كلها، وتصل إلى الشاشات عبر Provider.
///
/// كل دالة تعدّل البيانات تفعل ثلاثة أشياء بالترتيب:
/// تغيّر القيمة، ثم تحفظها في [NotesStorage]، ثم تخبر الشاشات لتتحدث.
class AppStore extends ChangeNotifier {
  AppStore({
    NotesStorage? storage,
    PinVault? pins,
    List<Note>? notes,
    List<NoteFolder>? folders,
    List<NoteTemplate>? templates,
  })  : _storage = storage ?? MemoryStorage(),
        _pins = pins ?? MemoryPinVault(),
        _notes = notes ?? [],
        folders = folders ?? [],
        templates = templates ?? [] {
    purgeOldTrash();
  }

  factory AppStore.withSampleData() => AppStore(
        notes: SampleData.notes(),
        folders: SampleData.folders(),
        templates: SampleData.templates(),
      );

  /// يقرأ كل المحفوظ من الجهاز. عند أول تشغيل يضيف البيانات التجريبية.
  static Future<AppStore> open(NotesStorage storage, PinVault pins) async {
    final settings = storage.readAll(StorageTable.settings);
    if (settings.isEmpty) {
      for (final note in SampleData.notes()) {
        await storage.put(StorageTable.notes, note.id, note.toMap());
      }
      for (final folder in SampleData.folders()) {
        await storage.put(StorageTable.folders, folder.id, folder.toMap());
      }
    }

    var damaged = 0;
    List<T> read<T>(
      StorageTable table,
      T Function(Map<String, dynamic> map) parse,
    ) {
      final result = <T>[];
      for (final map in storage.readAll(table)) {
        try {
          result.add(parse(map));
        } catch (_) {
          // عنصر تالف واحد لا يمنع فتح بقية الملاحظات، ولا نحذفه.
          damaged++;
        }
      }
      return result;
    }

    final notes = read(StorageTable.notes, Note.fromMap);
    final store = AppStore(
      storage: storage,
      pins: pins,
      notes: notes.where((note) => !note.isEmpty).toList(),
      folders: read(StorageTable.folders, NoteFolder.fromMap),
      templates: [
        ...SampleData.templates(),
        ...read(StorageTable.templates, NoteTemplate.fromMap),
      ],
    );
    if (settings.isEmpty) {
      await store._saveSettings();
    } else {
      store._readSettings(settings.first);
    }

    try {
      store._lockEnabled = await pins.hasPin;
    } catch (_) {
      // إن تعذر التأكد من وجود رمز نبقي التطبيق مقفلًا، فهذا أكثر أمانًا.
      store._lockEnabled = store.onboarded;
      store._report('تعذر قراءة الرمز السري من الجهاز');
    }

    if (damaged > 0) {
      store._report('تعذر قراءة بعض العناصر المحفوظة، والباقي سليم');
    } else if (store.autoClean) {
      // لا ننظف عند وجود ملاحظة تالفة، فقد تكون الصور تابعة لها.
      await store.cleanUnusedImages();
    }
    return store;
  }

  static const maxPinned = 3;
  static const trashDays = 30;
  static const _settingsId = 'app';

  final NotesStorage _storage;
  final PinVault _pins;
  final List<Note> _notes;
  final List<NoteFolder> folders;
  final List<NoteTemplate> templates;

  // ---------- الحفظ ومعالجة الأخطاء ----------

  /// آخر رسالة خطأ. يعرضها app.dart أسفل الشاشة.
  final error = ValueNotifier<String?>(null);

  SaveStatus _saveStatus = SaveStatus.saved;
  SaveStatus get saveStatus => _saveStatus;

  final _unsaved = <Note>{};
  Timer? _saveTimer;
  bool _disposed = false;

  void _report(String message) => error.value = message;

  void _changed() {
    if (!_disposed) notifyListeners();
  }

  /// ينفذ عملية تخزين، ويعيد false مع رسالة إن فشلت.
  Future<bool> _try(Future<void> Function() job, String failure) async {
    try {
      await job();
      return true;
    } catch (_) {
      _report(failure);
      return false;
    }
  }

  /// أثناء الكتابة ننتظر توقفًا قصيرًا بدل الحفظ مع كل حرف.
  void _scheduleSave(Note note) {
    _unsaved.add(note);
    _saveStatus = SaveStatus.saving;
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 400), flush);
  }

  /// يحفظ كل الملاحظات المعلقة فورًا.
  Future<void> flush() async {
    _saveTimer?.cancel();
    if (_unsaved.isEmpty) return;
    final batch = _unsaved.toList();
    _unsaved.clear();
    final saved = await _try(() async {
      for (final note in batch) {
        if (!_notes.contains(note)) continue;
        await _storage.put(StorageTable.notes, note.id, note.toMap());
      }
    }, 'تعذر حفظ الملاحظة. قد تكون مساحة الجهاز ممتلئة.');
    // عند الفشل تبقى الملاحظات في الانتظار لإعادة المحاولة.
    if (!saved) _unsaved.addAll(batch);
    _saveStatus = !saved
        ? SaveStatus.failed
        : _unsaved.isEmpty
            ? SaveStatus.saved
            : SaveStatus.saving;
    _changed();
  }

  void _saveNow(Note note) {
    _scheduleSave(note);
    _changed();
    flush();
  }

  void _removeStored(Note note) {
    _unsaved.remove(note);
    final images = [
      for (final item in note.media)
        if (item.scene == null) item.id,
    ];
    _try(() async {
      await _storage.remove(StorageTable.notes, note.id);
      if (images.isNotEmpty) await _storage.deleteImages(images);
    }, 'تعذر حذف الملاحظة من الجهاز');
  }

  // ---------- الملف الشخصي والإعدادات ----------

  final themeMode = ValueNotifier<ThemeMode>(ThemeMode.light);
  bool onboarded = false;
  String userName = '';
  Scene avatar = Scene.flower;
  NoteTint defaultTint = NoteTint.lilac;
  bool optimizeImages = true;
  bool autoClean = true;

  void _readSettings(Map<String, dynamic> map) {
    themeMode.value =
        enumFrom(ThemeMode.values, map['themeMode'], ThemeMode.light);
    onboarded = map['onboarded'] == true;
    userName = map['userName'] as String? ?? '';
    avatar = enumFrom(Scene.values, map['avatar'], Scene.flower);
    defaultTint =
        enumFrom(NoteTint.values, map['defaultTint'], NoteTint.lilac);
    optimizeImages = map['optimizeImages'] != false;
    autoClean = map['autoClean'] != false;
  }

  Map<String, dynamic> _settingsMap() => {
        'themeMode': themeMode.value.name,
        'onboarded': onboarded,
        'userName': userName,
        'avatar': avatar.name,
        'defaultTint': defaultTint.name,
        'optimizeImages': optimizeImages,
        'autoClean': autoClean,
      };

  Future<bool> _saveSettings() => _try(
        () => _storage.put(StorageTable.settings, _settingsId, _settingsMap()),
        'تعذر حفظ الإعدادات',
      );

  /// لتعديل أي إعداد بسيط: store.update(() => store.autoClean = true)
  void update(VoidCallback change) {
    change();
    _saveSettings();
    _changed();
  }

  void setThemeMode(ThemeMode mode) => update(() => themeMode.value = mode);

  // ---------- الرمز السري ----------

  bool _lockEnabled = false;
  bool get lockEnabled => _lockEnabled;

  /// يحفظ الرمز، أو يلغي القفل إذا كان null.
  Future<bool> setPin(String? pin) async {
    final done = await _try(
      () => pin == null ? _pins.clear() : _pins.save(pin),
      'تعذر تغيير الرمز السري',
    );
    if (!done) return false;
    _lockEnabled = pin != null;
    _changed();
    return true;
  }

  Future<bool> checkPin(String pin) async {
    try {
      return await _pins.verify(pin);
    } catch (_) {
      _report('تعذر قراءة الرمز السري من الجهاز');
      return false;
    }
  }

  // ---------- القراءة ----------

  List<Note> _sorted(Iterable<Note> notes) =>
      notes.toList()..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

  List<Note> get activeNotes => _sorted(_notes.where((n) => n.isActive));
  List<Note> get pinnedNotes => activeNotes.where((n) => n.pinned).toList();
  List<Note> get recentNotes => activeNotes.where((n) => !n.pinned).toList();
  List<Note> get archivedNotes =>
      _sorted(_notes.where((n) => n.archived && n.deletedAt == null));
  List<Note> get trashedNotes =>
      _notes.where((n) => n.deletedAt != null).toList()
        ..sort((a, b) => b.deletedAt!.compareTo(a.deletedAt!));

  List<Note> search(NoteFilter filter) =>
      activeNotes.where(filter.matches).toList();

  List<String> get allTags =>
      {for (final note in activeNotes) ...note.tags}.toList();

  int countInFolder(String id) =>
      activeNotes.where((n) => n.folderId == id).length;

  NoteFolder? folderOf(Note note) {
    for (final folder in folders) {
      if (folder.id == note.folderId) return folder;
    }
    return null;
  }

  int daysLeftInTrash(Note note) {
    final passed = DateTime.now().difference(note.deletedAt!).inDays;
    return (trashDays - passed).clamp(0, trashDays);
  }

  List<({Note note, MediaItem item})> get allMedia => [
        for (final note in activeNotes)
          for (final item in note.media) (note: note, item: item),
      ]..sort((a, b) => b.item.addedAt.compareTo(a.item.addedAt));

  double get imagesMb => _notes
      .expand((n) => n.media)
      .fold<double>(0, (sum, m) => sum + m.sizeMb);
  double get notesMb => _notes.fold<double>(
      0,
      (sum, n) =>
          sum + utf8.encode('${n.title}${n.plainText}').length / 1048576);
  double get totalMb => imagesMb + notesMb;

  // ---------- الملاحظات ----------

  Note createNote({NoteTemplate? template, String? folderId}) {
    final note = Note(
      title: template?.name ?? '',
      tint: template?.tint ?? defaultTint,
      folderId: folderId,
      blocks: template == null || template.blocks.isEmpty
          ? null
          : [for (final block in template.blocks) block.copy(keepId: false)],
    );
    _notes.add(note);
    _scheduleSave(note);
    _changed();
    return note;
  }

  /// يعدّل الملاحظة ويحفظها ويحدّث تاريخها.
  void edit(Note note, VoidCallback change) {
    change();
    note.updatedAt = DateTime.now();
    _scheduleSave(note);
    _changed();
  }

  void discardIfEmpty(Note note) {
    if (!note.isEmpty || !_notes.remove(note)) return;
    _removeStored(note);
    if (_unsaved.isEmpty) _saveStatus = SaveStatus.saved;
    _changed();
  }

  /// يعيد false إذا كانت الملاحظات المثبتة قد بلغت الحد الأعلى.
  bool togglePin(Note note) {
    if (!note.pinned && pinnedNotes.length >= maxPinned) return false;
    note.pinned = !note.pinned;
    _saveNow(note);
    return true;
  }

  void setArchived(Note note, bool value) {
    note.archived = value;
    if (value) note.pinned = false;
    _saveNow(note);
  }

  void moveToTrash(Note note) {
    note
      ..deletedAt = DateTime.now()
      ..pinned = false;
    _saveNow(note);
  }

  void restore(Note note) {
    note.deletedAt = null;
    _saveNow(note);
  }

  void deleteForever(Note note) {
    _notes.remove(note);
    _removeStored(note);
    _changed();
  }

  void purgeOldTrash() {
    final expired = _notes
        .where((n) =>
            n.deletedAt != null &&
            DateTime.now().difference(n.deletedAt!).inDays >= trashDays)
        .toList();
    for (final note in expired) {
      _notes.remove(note);
      _removeStored(note);
    }
  }

  // ---------- الصور والمرفقات ----------

  Future<Uint8List?> readImage(String id) => _storage.readImage(id);

  /// يحفظ الصور أولًا ثم يربطها بالملاحظة، حتى لا يظهر مرفق بلا صورة.
  Future<bool> addMedia(
    Note note,
    List<MediaItem> items,
    Map<String, Uint8List> bytes,
  ) async {
    final saved = await _try(() async {
      for (final item in items) {
        final data = bytes[item.id];
        if (data != null) await _storage.saveImage(item.id, data);
      }
    }, 'تعذر حفظ الصور. قد تكون مساحة الجهاز ممتلئة.');
    if (saved) edit(note, () => note.media.addAll(items));
    return saved;
  }

  Future<MediaItem?> replaceImage(
    Note note,
    MediaItem old,
    Uint8List bytes,
  ) async {
    final item = MediaItem(
      title: 'صورة من المعرض',
      sizeMb: bytes.length / 1048576,
      addedAt: old.addedAt,
    );
    final saved = await _try(
      () => _storage.saveImage(item.id, bytes),
      'تعذر حفظ الصورة. قد تكون مساحة الجهاز ممتلئة.',
    );
    final index = note.media.indexOf(old);
    if (!saved || index < 0) return null;
    edit(note, () => note.media[index] = item);
    _deleteImage(old);
    return item;
  }

  void removeMedia(Note note, MediaItem item) {
    edit(note, () => note.media.remove(item));
    _deleteImage(item);
  }

  void _deleteImage(MediaItem item) {
    if (item.scene != null) return;
    _try(() => _storage.deleteImages([item.id]), 'تعذر حذف الصورة من الجهاز');
  }

  /// صور محفوظة لم تعد تابعة لأي ملاحظة.
  List<String> get unusedImageIds {
    final used = {
      for (final note in _notes)
        for (final item in note.media) item.id,
    };
    return _storage.imageIds.where((id) => !used.contains(id)).toList();
  }

  Future<bool> cleanUnusedImages() async {
    final unused = unusedImageIds;
    if (unused.isEmpty) return true;
    final done = await _try(
      () => _storage.deleteImages(unused),
      'تعذر تنظيف الصور',
    );
    _changed();
    return done;
  }

  // ---------- النسخ الاحتياطي ----------

  /// يجمع كل البيانات والصور في ملف مضغوط واحد. لا يشمل الرمز السري.
  Future<Uint8List> createBackup() async {
    await flush();
    final images = <String, Uint8List>{};
    for (final note in _notes) {
      for (final item in note.media) {
        if (item.scene != null) continue;
        final bytes = await _storage.readImage(item.id);
        if (bytes != null) images[item.id] = bytes;
      }
    }
    return BackupCodec.encode(
      BackupData(
        notes: _notes,
        folders: folders,
        templates: templates.where((t) => t.isCustom).toList(),
        settings: _settingsMap(),
        images: images,
      ),
    );
  }

  /// يستبدل البيانات الحالية بمحتوى النسخة.
  /// نفحص الملف كاملًا قبل أن نغيّر أي شيء، ونحذف القديم في النهاية فقط.
  Future<bool> restoreBackup(Uint8List file) async {
    final backup = BackupCodec.decode(file);
    await flush();

    final oldNotes = {for (final note in _notes) note.id};
    final oldFolders = {for (final folder in folders) folder.id};
    final custom = templates.where((t) => t.isCustom).toList();
    final oldTemplates = {for (final template in custom) template.id};

    final written = await _try(() async {
      for (final MapEntry(key: id, value: bytes) in backup.images.entries) {
        await _storage.saveImage(id, bytes);
      }
      for (final note in backup.notes) {
        await _storage.put(StorageTable.notes, note.id, note.toMap());
        oldNotes.remove(note.id);
      }
      for (final folder in backup.folders) {
        await _storage.put(StorageTable.folders, folder.id, folder.toMap());
        oldFolders.remove(folder.id);
      }
      for (final template in backup.templates) {
        await _storage.put(
          StorageTable.templates,
          template.id,
          template.toMap(),
        );
        oldTemplates.remove(template.id);
      }
      for (final id in oldNotes) {
        await _storage.remove(StorageTable.notes, id);
      }
      for (final id in oldFolders) {
        await _storage.remove(StorageTable.folders, id);
      }
      for (final id in oldTemplates) {
        await _storage.remove(StorageTable.templates, id);
      }
    }, 'تعذرت استعادة النسخة. قد تكون مساحة الجهاز ممتلئة.');
    if (!written) return false;

    _unsaved.clear();
    _saveStatus = SaveStatus.saved;
    _notes
      ..clear()
      ..addAll(backup.notes);
    folders
      ..clear()
      ..addAll(backup.folders);
    templates
      ..removeWhere((t) => t.isCustom)
      ..addAll(backup.templates);
    _readSettings(backup.settings);
    onboarded = true;
    await _saveSettings();
    purgeOldTrash();
    await cleanUnusedImages();
    _changed();
    return true;
  }

  // ---------- المجلدات ----------

  /// يتحقق من الاسم ويمنع تكراره. يعيد رسالة الخطأ أو null.
  String? checkFolderName(String name, {NoteFolder? except}) {
    final problem = Validators.required(name, max: 30);
    if (problem != null) return problem;
    final taken = folders.any((f) => f != except && f.name == name.trim());
    return taken ? 'يوجد مجلد بهذا الاسم' : null;
  }

  void _saveFolder(NoteFolder folder) {
    _try(
      () => _storage.put(StorageTable.folders, folder.id, folder.toMap()),
      'تعذر حفظ المجلد',
    );
    _changed();
  }

  void addFolder(String name) {
    final tints = NoteTint.values.skip(1).toList();
    final folder =
        NoteFolder(name: name, tint: tints[folders.length % tints.length]);
    folders.add(folder);
    _saveFolder(folder);
  }

  void renameFolder(NoteFolder folder, String name) {
    folder.name = name;
    _saveFolder(folder);
  }

  /// يحذف المجلد وتبقى ملاحظاته دون مجلد.
  void deleteFolder(NoteFolder folder) {
    for (final note in _notes.where((n) => n.folderId == folder.id)) {
      note.folderId = null;
      _scheduleSave(note);
    }
    folders.remove(folder);
    _try(
      () => _storage.remove(StorageTable.folders, folder.id),
      'تعذر حذف المجلد',
    );
    _changed();
  }

  // ---------- القوالب ----------

  void _saveTemplate(NoteTemplate template) {
    _try(
      () =>
          _storage.put(StorageTable.templates, template.id, template.toMap()),
      'تعذر حفظ القالب',
    );
    _changed();
  }

  void addTemplate(NoteTemplate template) {
    templates.add(template);
    _saveTemplate(template);
  }

  void updateTemplate(NoteTemplate template, VoidCallback change) {
    change();
    _saveTemplate(template);
  }

  void deleteTemplate(NoteTemplate template) {
    templates.remove(template);
    _try(
      () => _storage.remove(StorageTable.templates, template.id),
      'تعذر حذف القالب',
    );
    _changed();
  }

  NoteTemplate duplicateTemplate(NoteTemplate source) {
    final copy = NoteTemplate(
      name: '${source.name} (نسخة)',
      description: source.description,
      category: source.category,
      tint: source.tint,
      icon: source.icon,
      blocks: [for (final b in source.blocks) b.copy(keepId: false)],
      isCustom: true,
    );
    addTemplate(copy);
    return copy;
  }

  @override
  void dispose() {
    _disposed = true;
    _saveTimer?.cancel();
    themeMode.dispose();
    error.dispose();
    super.dispose();
  }
}
