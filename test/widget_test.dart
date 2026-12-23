import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khatira/app.dart';
import 'package:khatira/core/theme/app_palette.dart';
import 'package:khatira/core/app_exception.dart';
import 'package:khatira/data/app_store.dart';
import 'package:khatira/core/validators.dart';
import 'package:khatira/data/models.dart';
import 'package:khatira/data/notes_storage.dart';
import 'package:khatira/data/pin_vault.dart';

void main() {
  for (final size in const [Size(390, 844), Size(1200, 800)]) {
    testWidgets('التطبيق يفتح وينتقل إلى الرئيسية بمقاس $size',
        (tester) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(KhatiraApp(store: AppStore.withSampleData()));
      expect(find.text('خاطرة'), findsOneWidget);

      await tester.ensureVisible(find.text('ابدئي الكتابة'));
      await tester.tap(find.text('ابدئي الكتابة'));
      await tester.pumpAndSettle();
      expect(find.text('المثبتة'), findsOneWidget);
    });
  }

  test('لا يمكن تثبيت أكثر من ثلاث ملاحظات', () {
    final store = AppStore(notes: [for (var i = 0; i < 4; i++) Note()]);
    final notes = store.activeNotes;
    for (final note in notes.take(3)) {
      expect(store.togglePin(note), isTrue);
    }
    expect(store.togglePin(notes.last), isFalse);
  });

  test('البحث يشمل الوسوم ويحترم اللون', () {
    final store = AppStore(
      notes: [
        Note(title: 'أ', tags: ['سفر'], tint: NoteTint.sky),
        Note(title: 'ب', tags: ['سفر'], tint: NoteTint.rose),
      ],
    );
    expect(store.search(const NoteFilter(query: 'سفر')).length, 2);
    expect(
      store
          .search(const NoteFilter(query: 'سفر', tint: NoteTint.sky))
          .single
          .title,
      'أ',
    );
  });

  test('الملاحظة تبقى محفوظة بعد إعادة فتح التطبيق', () async {
    final storage = MemoryStorage();
    final first = await AppStore.open(storage, MemoryPinVault());
    final note = first.createNote();
    first.edit(note, () {
      note
        ..title = 'اختبار الحفظ'
        ..tags.add('مهم')
        ..blocks = [
          NoteBlock(type: BlockType.check, text: 'مهمة', done: true),
        ];
    });
    await first.flush();
    expect(first.saveStatus, SaveStatus.saved);

    final second = await AppStore.open(storage, MemoryPinVault());
    final loaded = second.activeNotes.firstWhere((n) => n.id == note.id);
    expect(loaded.title, 'اختبار الحفظ');
    expect(loaded.tags, ['مهم']);
    expect(loaded.blocks.single.done, isTrue);
  });

  test('فشل الحفظ يظهر رسالة ثم تنجح إعادة المحاولة', () async {
    final storage = MemoryStorage();
    final store = AppStore(storage: storage);
    final note = store.createNote();
    store.edit(note, () => note.title = 'مهم');

    storage.failWrites = true;
    await store.flush();
    expect(store.saveStatus, SaveStatus.failed);
    expect(store.error.value, isNotNull);

    storage.failWrites = false;
    await store.flush();
    expect(store.saveStatus, SaveStatus.saved);
    expect(storage.readAll(StorageTable.notes).single['title'], 'مهم');
  });

  test('حذف المرفق يحذف صورته من التخزين', () async {
    final storage = MemoryStorage();
    final store = AppStore(storage: storage);
    final note = store.createNote();
    final item = MediaItem(title: 'صورة', sizeMb: 0.1);
    await store.addMedia(note, [item], {
      item.id: Uint8List.fromList([1, 2, 3]),
    });
    expect(await store.readImage(item.id), isNotNull);

    store.removeMedia(note, item);
    await store.flush();
    expect(await store.readImage(item.id), isNull);
  });

  test('النسخة الاحتياطية تعيد الملاحظات والصور', () async {
    final source = AppStore(storage: MemoryStorage());
    final note = source.createNote();
    source.edit(note, () => note.title = 'ذكرى');
    final item = MediaItem(title: 'صورة', sizeMb: 0.1);
    await source.addMedia(note, [item], {
      item.id: Uint8List.fromList([1, 2, 3]),
    });
    source.addFolder('السفر');
    final file = await source.createBackup();

    final target = AppStore(storage: MemoryStorage());
    final old = target.createNote();
    target.edit(old, () => old.title = 'قديمة');
    expect(await target.restoreBackup(file), isTrue);

    expect(target.activeNotes.single.title, 'ذكرى');
    expect(target.folders.single.name, 'السفر');
    expect(await target.readImage(item.id), [1, 2, 3]);
  });

  test('ملف غير صالح لا يغيّر الملاحظات الحالية', () async {
    final store = AppStore(storage: MemoryStorage());
    final note = store.createNote();
    store.edit(note, () => note.title = 'مهمة');
    await expectLater(
      store.restoreBackup(Uint8List.fromList([9, 9, 9])),
      throwsA(isA<AppException>()),
    );
    expect(store.activeNotes.single.title, 'مهمة');
  });

  test('الرمز السري يقفل التطبيق ويتحقق منه', () async {
    final store = AppStore();
    expect(await store.setPin('2580'), isTrue);
    expect(store.lockEnabled, isTrue);
    expect(await store.checkPin('1111'), isFalse);
    expect(await store.checkPin('2580'), isTrue);
  });

  test('التحقق من المدخلات', () {
    expect(Validators.pin('1234'), isNotNull);
    expect(Validators.pin('7777'), isNotNull);
    expect(Validators.pin('2580'), isNull);
    expect(Validators.url('كلام عادي'), isNotNull);
    expect(Validators.normalizeUrl('flutter.dev'), 'https://flutter.dev');

    final store = AppStore()..addFolder('الدراسة');
    expect(store.checkFolderName(' الدراسة '), isNotNull);
    expect(store.checkFolderName('السفر'), isNull);
  });

  test('تُحذف ملاحظات السلة بعد 30 يومًا', () {
    final store = AppStore(
      notes: [
        Note(deletedAt: DateTime.now().subtract(const Duration(days: 31))),
        Note(deletedAt: DateTime.now().subtract(const Duration(days: 5))),
      ],
    );
    expect(store.trashedNotes.length, 1);
  });
}
