# خاطرة: واجهات تطبيق الملاحظات

## التشغيل

```
flutter create --project-name khatira .
flutter pub get
flutter analyze
flutter test
flutter run -d web-server --web-port 5000
```

ثم افتحي العنوان الظاهر في كروم. ثبّتي رقم المنفذ دائمًا، لأن المتصفح يربط البيانات المحفوظة بالعنوان.

## تنظيم الملفات

```
lib/
  main.dart                    نقطة البداية
  bootstrap.dart               فتح قاعدة البيانات قبل العرض
  app.dart                     الثيم واللغة والقفل ورسائل الأخطاء
  core/
    theme/app_palette.dart     الألوان الفاتحة والداكنة
    theme/app_theme.dart       الخطوط والأزرار والحقول
    responsive.dart            نقاط التحول والشبكات المتجاوبة
    validators.dart            التحقق من المدخلات
    arabic_format.dart         الأعداد والتواريخ والأحجام
  data/
    models.dart                الملاحظة والمجلد والقالب والمرفق
    app_store.dart             حالة التطبيق وعملياته
    notes_storage.dart         ما نطلبه من أي قاعدة بيانات
    hive_storage.dart          التنفيذ الفعلي بقاعدة هايف
    pin_vault.dart             حفظ الرمز السري والتحقق منه
    image_service.dart         اختيار الصور وفحصها
    backup_codec.dart          تحويل البيانات إلى ملف مضغوط والعكس
    note_pdf.dart              تحويل الملاحظة إلى ملف بي دي إف
    file_service.dart          حفظ الملفات واختيارها من الجهاز
    app_scope.dart             توصيل الحالة إلى الشاشات
    sample_data.dart           البيانات التجريبية
  widgets/                     الويدجتات المشتركة
  screens/                     الشاشات
test/widget_test.dart
```

## أهم الويدجتات المشتركة

| الويدجت | الاستخدام |
|---|---|
| `AppPage` | هيكل كل الشاشات |
| `SoftCard` | كل البطاقات |
| `NoteCard` | الرئيسية والبحث والأرشيف والسلة |
| `AdaptiveGrid` | كل الشبكات المتجاوبة |
| `LinkRow` و `SwitchRow` | صفوف الإعدادات والنسخ والتخزين |
| `TintPicker` و `AppChip` | اختيار اللون والتصفية والوسوم |
| `MediaTile` | المعرض والعارض والمرفقات |

## ملاحظات

لتشغيله على آيفون أضيفي سبب استخدام الصور والكاميرا في هذا الملف:

```
ios/Runner/Info.plist
NSPhotoLibraryUsageDescription
NSCameraUsageDescription
```

الخطوط مرفقة داخل المشروع برخصة مفتوحة، ونص الرخصة في مجلد الخطوط.
