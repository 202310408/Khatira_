import 'package:flutter/material.dart';

import '../core/theme/app_palette.dart';

/// الرسومات المستخدمة مكان الصور في النسخة التجريبية.
enum Scene { hills, sea, coffee, flower, books }

/// يحوّل الاسم المحفوظ إلى قيمة، مع بديل آمن إن كان غير معروف.
T enumFrom<T extends Enum>(List<T> values, Object? name, T fallback) =>
    values.asNameMap()[name] ?? fallback;

DateTime _dateFrom(Object? value) => value is int
    ? DateTime.fromMillisecondsSinceEpoch(value)
    : DateTime.now();

List<Map<String, dynamic>> _mapsFrom(Object? value) => [
      for (final item in (value as List?) ?? const [])
        Map<String, dynamic>.from(item as Map),
    ];

int _lastId = 0;
String newId() => '${DateTime.now().microsecondsSinceEpoch}-${_lastId++}';

enum BlockType {
  paragraph,
  heading,
  bullet,
  numbered,
  check,
  table,
  code,
  link;

  /// أنواع تُكتب كسطر نصي ويمكن التحويل بينها.
  bool get isLine => index <= check.index;
}

/// سطر أو عنصر واحد داخل الملاحظة.
class NoteBlock {
  NoteBlock({
    String? id,
    this.type = BlockType.paragraph,
    this.text = '',
    this.url = '',
    this.bold = false,
    this.italic = false,
    this.underline = false,
    this.strike = false,
    this.done = false,
    this.cells = const [],
  }) : id = id ?? newId();

  final String id;
  BlockType type;
  String text;
  String url;
  bool bold;
  bool italic;
  bool underline;
  bool strike;
  bool done;
  List<List<String>> cells;

  factory NoteBlock.fromMap(Map<String, dynamic> map) => NoteBlock(
        id: map['id'] as String?,
        type: enumFrom(BlockType.values, map['type'], BlockType.paragraph),
        text: map['text'] as String? ?? '',
        url: map['url'] as String? ?? '',
        bold: map['bold'] == true,
        italic: map['italic'] == true,
        underline: map['underline'] == true,
        strike: map['strike'] == true,
        done: map['done'] == true,
        cells: [
          for (final row in (map['cells'] as List?) ?? const [])
            [for (final cell in row as List) '$cell'],
        ],
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'type': type.name,
        'text': text,
        'url': url,
        'bold': bold,
        'italic': italic,
        'underline': underline,
        'strike': strike,
        'done': done,
        'cells': [
          for (final row in cells) [...row],
        ],
      };

  NoteBlock copy({bool keepId = true}) => NoteBlock(
        id: keepId ? id : null,
        type: type,
        text: text,
        url: url,
        bold: bold,
        italic: italic,
        underline: underline,
        strike: strike,
        done: done,
        cells: [for (final row in cells) [...row]],
      );
}

class MediaItem {
  MediaItem({
    String? id,
    required this.title,
    this.scene,
    required this.sizeMb,
    DateTime? addedAt,
  })  : id = id ?? newId(),
        addedAt = addedAt ?? DateTime.now();

  final String id;
  final String title;

  /// رسم تجريبي. إذا كان null فالمرفق صورة حقيقية محفوظة بالمعرّف [id].
  final Scene? scene;
  final double sizeMb;
  final DateTime addedAt;

  factory MediaItem.fromMap(Map<String, dynamic> map) {
    return MediaItem(
      id: map['id'] as String?,
      title: map['title'] as String? ?? 'مرفق',
      scene: Scene.values.asNameMap()[map['scene']],
      sizeMb: (map['sizeMb'] as num?)?.toDouble() ?? 0,
      addedAt: _dateFrom(map['addedAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'scene': scene?.name,
        'sizeMb': sizeMb,
        'addedAt': addedAt.millisecondsSinceEpoch,
      };
}

class Note {
  Note({
    String? id,
    this.title = '',
    List<NoteBlock>? blocks,
    this.folderId,
    List<String>? tags,
    this.tint = NoteTint.none,
    List<MediaItem>? media,
    this.pinned = false,
    this.archived = false,
    this.deletedAt,
    DateTime? updatedAt,
  })  : id = id ?? newId(),
        blocks = blocks ?? [NoteBlock()],
        tags = tags ?? [],
        media = media ?? [],
        updatedAt = updatedAt ?? DateTime.now();

  final String id;
  String title;
  List<NoteBlock> blocks;
  String? folderId;
  List<String> tags;
  NoteTint tint;
  List<MediaItem> media;
  bool pinned;
  bool archived;
  DateTime? deletedAt;
  DateTime updatedAt;

  factory Note.fromMap(Map<String, dynamic> map) {
    final blocks = _mapsFrom(map['blocks']).map(NoteBlock.fromMap).toList();
    return Note(
      id: map['id'] as String,
      title: map['title'] as String? ?? '',
      blocks: blocks.isEmpty ? null : blocks,
      folderId: map['folderId'] as String?,
      tags: [for (final tag in (map['tags'] as List?) ?? const []) '$tag'],
      tint: enumFrom(NoteTint.values, map['tint'], NoteTint.none),
      media: _mapsFrom(map['media'])
          // مقاطع الفيديو التجريبية من النسخ السابقة لم تعد مدعومة.
          .where((item) => item['seconds'] == null)
          .map(MediaItem.fromMap)
          .toList(),
      pinned: map['pinned'] == true,
      archived: map['archived'] == true,
      deletedAt: map['deletedAt'] == null ? null : _dateFrom(map['deletedAt']),
      updatedAt: _dateFrom(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'blocks': [for (final block in blocks) block.toMap()],
        'folderId': folderId,
        'tags': [...tags],
        'tint': tint.name,
        'media': [for (final item in media) item.toMap()],
        'pinned': pinned,
        'archived': archived,
        'deletedAt': deletedAt?.millisecondsSinceEpoch,
        'updatedAt': updatedAt.millisecondsSinceEpoch,
      };

  bool get isActive => !archived && deletedAt == null;

  Iterable<NoteBlock> get checks =>
      blocks.where((b) => b.type == BlockType.check);
  int get checksDone => checks.where((b) => b.done).length;
  bool get hasOpenChecks => checks.any((b) => !b.done);

  String get displayTitle => title.trim().isEmpty ? 'بدون عنوان' : title.trim();

  /// كل النص القابل للبحث.
  String get plainText => [
        for (final block in blocks)
          if (block.type == BlockType.table)
            block.cells.expand((row) => row).join(' ')
          else
            block.text,
      ].where((t) => t.trim().isNotEmpty).join(' ');

  bool get isEmpty => title.trim().isEmpty && plainText.isEmpty && media.isEmpty;
}

class NoteFolder {
  NoteFolder({String? id, required this.name, required this.tint})
      : id = id ?? newId();

  factory NoteFolder.fromMap(Map<String, dynamic> map) => NoteFolder(
        id: map['id'] as String,
        name: map['name'] as String? ?? 'مجلد',
        tint: enumFrom(NoteTint.values, map['tint'], NoteTint.lilac),
      );

  final String id;
  String name;
  NoteTint tint;

  Map<String, dynamic> toMap() => {'id': id, 'name': name, 'tint': tint.name};
}

/// أيقونات القوالب. نحفظ الاسم في قاعدة البيانات بدل الأيقونة نفسها.
enum TemplateIcon {
  flower(Icons.local_florist_rounded),
  school(Icons.school_rounded),
  work(Icons.work_rounded),
  travel(Icons.flight_takeoff_rounded),
  food(Icons.restaurant_rounded),
  meeting(Icons.groups_rounded),
  book(Icons.menu_book_rounded),
  custom(Icons.auto_awesome_rounded);

  const TemplateIcon(this.data);
  final IconData data;
}

class NoteTemplate {
  NoteTemplate({
    String? id,
    required this.name,
    required this.description,
    required this.category,
    required this.tint,
    required this.icon,
    required this.blocks,
    this.isCustom = false,
  }) : id = id ?? newId();

  final String id;
  String name;
  String description;
  String category;
  NoteTint tint;
  TemplateIcon icon;
  List<NoteBlock> blocks;
  final bool isCustom;

  factory NoteTemplate.fromMap(Map<String, dynamic> map) => NoteTemplate(
        id: map['id'] as String,
        name: map['name'] as String? ?? 'قالب',
        description: map['description'] as String? ?? '',
        category: map['category'] as String? ?? 'قوالبي',
        tint: enumFrom(NoteTint.values, map['tint'], NoteTint.lilac),
        icon: enumFrom(TemplateIcon.values, map['icon'], TemplateIcon.custom),
        blocks: _mapsFrom(map['blocks']).map(NoteBlock.fromMap).toList(),
        isCustom: true,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'description': description,
        'category': category,
        'tint': tint.name,
        'icon': icon.name,
        'blocks': [for (final block in blocks) block.toMap()],
      };
}

/// شروط البحث والتصفية.
class NoteFilter {
  const NoteFilter({
    this.query = '',
    this.thisMonth = false,
    this.pinnedOnly = false,
    this.withMedia = false,
    this.openChecks = false,
    this.folderId,
    this.tint,
  });

  final String query;
  final bool thisMonth;
  final bool pinnedOnly;
  final bool withMedia;
  final bool openChecks;
  final String? folderId;
  final NoteTint? tint;

  NoteFilter copyWith({
    String? query,
    bool? thisMonth,
    bool? pinnedOnly,
    bool? withMedia,
    bool? openChecks,
    String? Function()? folderId,
    NoteTint? Function()? tint,
  }) =>
      NoteFilter(
        query: query ?? this.query,
        thisMonth: thisMonth ?? this.thisMonth,
        pinnedOnly: pinnedOnly ?? this.pinnedOnly,
        withMedia: withMedia ?? this.withMedia,
        openChecks: openChecks ?? this.openChecks,
        folderId: folderId == null ? this.folderId : folderId(),
        tint: tint == null ? this.tint : tint(),
      );

  bool matches(Note note) {
    final q = query.trim().toLowerCase();
    if (q.isNotEmpty) {
      final haystack =
          '${note.title} ${note.plainText} ${note.tags.join(' ')}'.toLowerCase();
      if (!haystack.contains(q)) return false;
    }
    if (thisMonth) {
      final now = DateTime.now();
      if (note.updatedAt.year != now.year ||
          note.updatedAt.month != now.month) {
        return false;
      }
    }
    if (pinnedOnly && !note.pinned) return false;
    if (withMedia && note.media.isEmpty) return false;
    if (openChecks && !note.hasOpenChecks) return false;
    if (folderId != null && note.folderId != folderId) return false;
    if (tint != null && note.tint != tint) return false;
    return true;
  }
}
