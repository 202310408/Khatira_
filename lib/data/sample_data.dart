import '../core/theme/app_palette.dart';
import 'models.dart';

/// بيانات تجريبية لعرض الواجهات. تُضاف مرة واحدة عند أول تشغيل، والقوالب الجاهزة تأتي من هنا دائمًا.
abstract final class SampleData {
  static const _study = 'study';
  static const _diary = 'diary';
  static const _travel = 'travel';
  static const _recipes = 'recipes';

  static DateTime _ago(int days) =>
      DateTime.now().subtract(Duration(days: days));

  static NoteBlock _p(String text) => NoteBlock(text: text);
  static NoteBlock _h(String text) =>
      NoteBlock(type: BlockType.heading, text: text);
  static NoteBlock _b(String text) =>
      NoteBlock(type: BlockType.bullet, text: text);
  static NoteBlock _n(String text) =>
      NoteBlock(type: BlockType.numbered, text: text);
  static NoteBlock _c(String text, [bool done = false]) =>
      NoteBlock(type: BlockType.check, text: text, done: done);

  static List<NoteFolder> folders() => [
        NoteFolder(id: _study, name: 'الدراسة', tint: NoteTint.sage),
        NoteFolder(id: _diary, name: 'يومياتي', tint: NoteTint.rose),
        NoteFolder(id: _travel, name: 'السفر', tint: NoteTint.sky),
        NoteFolder(id: _recipes, name: 'الوصفات', tint: NoteTint.butter),
      ];

  static List<Note> notes() => [
        Note(
          title: 'رحلة أبها',
          folderId: _travel,
          tint: NoteTint.sky,
          pinned: true,
          tags: ['سفر'],
          updatedAt: _ago(2),
          blocks: [_p('ضباب الصباح والمشي بين الأشجار'), _b('السودة'), _b('الحبلة')],
          media: [
            MediaItem(title: 'قمة السودة', scene: Scene.hills, sizeMb: 1.2, addedAt: _ago(2)),
            MediaItem(title: 'زهور الطريق', scene: Scene.flower, sizeMb: 0.9, addedAt: _ago(3)),
          ],
        ),
        Note(
          title: 'كتب الشتاء',
          folderId: _diary,
          tint: NoteTint.lilac,
          pinned: true,
          tags: ['كتب'],
          updatedAt: _ago(4),
          blocks: [_n('رواية قصيرة'), _n('كتاب عن العادات'), _n('ديوان شعر')],
          media: [
            MediaItem(title: 'رف الكتب', scene: Scene.books, sizeMb: 1.1, addedAt: _ago(4)),
          ],
        ),
        Note(
          title: 'وصفة الكيك',
          folderId: _recipes,
          tint: NoteTint.butter,
          pinned: true,
          tags: ['أفكار'],
          updatedAt: _ago(5),
          blocks: [
            _p('كيك القهوة مع طبقة كراميل'),
            _h('المقادير'),
            _b('كوبان من الدقيق'),
            _b('ملعقتان من القهوة'),
          ],
          media: [
            MediaItem(title: 'قهوة الصباح', scene: Scene.coffee, sizeMb: 0.8, addedAt: _ago(5)),
          ],
        ),
        Note(
          title: 'مهام الأسبوع',
          folderId: _study,
          tint: NoteTint.sage,
          tags: ['مهم'],
          updatedAt: _ago(0),
          blocks: [
            _p('أسبوع خفيف بإذن الله، خطوة واحدة كل يوم.'),
            _c('مراجعة الفصل الثالث', true),
            _c('ترتيب المكتب', true),
            _c('مشي نصف ساعة'),
            _c('الاتصال بجدتي'),
            NoteBlock(type: BlockType.table, cells: [
              ['المادة', 'اليوم', 'الوقت'],
              ['البرمجة', 'الأحد', 'ساعتان'],
              ['الإحصاء', 'الثلاثاء', 'ساعة'],
            ]),
            NoteBlock(
              type: BlockType.code,
              text: 'if (done) {\n  rest("10 min");\n}',
            ),
          ],
        ),
        Note(
          title: 'ثلاثة أشياء أسعدتني',
          folderId: _diary,
          tint: NoteTint.rose,
          tags: ['امتنان'],
          updatedAt: _ago(1),
          blocks: [_p('قهوة الصباح، ورسالة من نورة، والمطر')],
        ),
        Note(
          title: 'أفكار لغرفتي',
          tags: ['أفكار'],
          updatedAt: _ago(3),
          blocks: [_p('ستائر فاتحة وركن قراءة قرب النافذة')],
        ),
        Note(
          title: 'غروب جدة',
          folderId: _travel,
          tint: NoteTint.sky,
          tags: ['سفر'],
          updatedAt: _ago(9),
          blocks: [_p('الكورنيش قبل المغرب بنصف ساعة')],
          media: [
            MediaItem(
              title: 'غروب البحر',
              scene: Scene.sea,
              sizeMb: 1.4,
              addedAt: _ago(9),
            ),
          ],
        ),
        Note(
          title: 'خطة رمضان',
          tint: NoteTint.sage,
          archived: true,
          updatedAt: _ago(90),
          blocks: [_p('جدول القراءة والطبخ')],
        ),
        Note(
          title: 'رحلة الصيف',
          folderId: _travel,
          tint: NoteTint.sky,
          archived: true,
          updatedAt: _ago(120),
          blocks: [_p('الحجوزات والأماكن')],
        ),
        Note(
          title: 'قائمة تسوق قديمة',
          updatedAt: _ago(6),
          deletedAt: _ago(2),
          blocks: [_c('حليب'), _c('تمر')],
        ),
        Note(
          title: 'أفكار هدايا',
          updatedAt: _ago(40),
          deletedAt: _ago(26),
          blocks: [_p('دفتر وزهور')],
        ),
      ];

  static List<NoteTemplate> templates() => [
        NoteTemplate(
          name: 'يومياتي',
          description: 'كيف كان يومكِ، وما الذي تشكرين الله عليه',
          category: 'يوميات شخصية',
          tint: NoteTint.rose,
          icon: TemplateIcon.flower,
          blocks: [_h('كيف كان يومي؟'), _p(''), _h('أشكر الله على'), _n(''), _n(''), _n('')],
        ),
        NoteTemplate(
          name: 'ملخص محاضرة',
          description: 'الأفكار الرئيسية وما يحتاج مراجعة',
          category: 'التعليم',
          tint: NoteTint.sage,
          icon: TemplateIcon.school,
          blocks: [_h('الأفكار الرئيسية'), _b(''), _h('للمراجعة'), _c('')],
        ),
        NoteTemplate(
          name: 'خطة مشروع',
          description: 'الهدف والخطوات والمواعيد',
          category: 'الأعمال',
          tint: NoteTint.lilac,
          icon: TemplateIcon.work,
          blocks: [_h('الهدف'), _p(''), _h('الخطوات'), _c(''), _c('')],
        ),
        NoteTemplate(
          name: 'خطة رحلة',
          description: 'الأماكن والحجوزات والحقيبة',
          category: 'السفر',
          tint: NoteTint.sky,
          icon: TemplateIcon.travel,
          blocks: [_h('الأماكن'), _b(''), _h('الحقيبة'), _c('الشاحن'), _c('الهوية')],
        ),
        NoteTemplate(
          name: 'وصفة طبخ',
          description: 'المقادير والخطوات',
          category: 'الوصفات',
          tint: NoteTint.butter,
          icon: TemplateIcon.food,
          blocks: [_h('المقادير'), _b(''), _h('الطريقة'), _n('')],
        ),
        NoteTemplate(
          name: 'محضر اجتماع',
          description: 'النقاط والقرارات والمهام',
          category: 'الاجتماعات',
          tint: NoteTint.none,
          icon: TemplateIcon.meeting,
          blocks: [_h('النقاط'), _b(''), _h('القرارات'), _b(''), _h('المهام'), _c('')],
        ),
        NoteTemplate(
          name: 'ملخص كتاب',
          description: 'أفكار واقتباسات ورأيي',
          category: 'ملخصات الكتب',
          tint: NoteTint.lilac,
          icon: TemplateIcon.book,
          blocks: [_h('أهم الأفكار'), _b(''), _h('اقتباسات'), _p(''), _h('رأيي'), _p('')],
        ),
      ];
}
