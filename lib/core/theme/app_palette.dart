import 'package:flutter/material.dart';

/// ألوان الملاحظات والمجلدات والقوالب.
enum NoteTint {
  none('بدون لون'),
  rose('وردي'),
  lilac('بنفسجي'),
  sage('أخضر'),
  sky('أزرق'),
  butter('أصفر');

  const NoteTint(this.label);
  final String label;
}

/// كل ألوان التطبيق في مكان واحد. غيّري القيم هنا فيتغير التطبيق كله.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.surfaceSoft,
    required this.hero,
    required this.primary,
    required this.onPrimary,
    required this.link,
    required this.title,
    required this.text,
    required this.softText,
    required this.muted,
    required this.border,
    required this.codeBackground,
    required this.tints,
    required this.accents,
  });

  final Color background;
  final Color surface;
  final Color surfaceSoft;
  final Color hero;
  final Color primary;
  final Color onPrimary;

  /// لون الروابط والأيقونات البنفسجية فوق الخلفيات.
  final Color link;
  final Color title;
  final Color text;

  /// نص ثانوي فوق البطاقات الملونة.
  final Color softText;

  /// نص ثانوي فوق خلفية الصفحة.
  final Color muted;
  final Color border;
  final Color codeBackground;

  /// خلفية كل لون، بترتيب [NoteTint].
  final List<Color> tints;

  /// لون الأيقونات والنصوص المناسب فوق كل خلفية.
  final List<Color> accents;

  Color tint(NoteTint tint) => tints[tint.index];
  Color accent(NoteTint tint) => accents[tint.index];

  static const light = AppPalette(
    background: Color(0xFFF6F2FA),
    surface: Color(0xFFFFFFFF),
    surfaceSoft: Color(0xFFEBE2F4),
    hero: Color(0xFFDCCDEB),
    primary: Color(0xFF7A4E8C),
    onPrimary: Color(0xFFFFFFFF),
    link: Color(0xFF7A4E8C),
    title: Color(0xFF5E3A6E),
    text: Color(0xFF3B2A4A),
    softText: Color(0xFF55446A),
    muted: Color(0xFF66547A),
    border: Color(0xFFCDBBDD),
    codeBackground: Color(0xFF3B2A4A),
    tints: [
      Color(0xFFFFFFFF),
      Color(0xFFF6D9DF),
      Color(0xFFE4D8F0),
      Color(0xFFCFE0CF),
      Color(0xFFD5E3EE),
      Color(0xFFF8E9C6),
    ],
    accents: [
      Color(0xFF7A4E8C),
      Color(0xFF8A3552),
      Color(0xFF5E3A6E),
      Color(0xFF3F5F48),
      Color(0xFF34597A),
      Color(0xFF7A5A14),
    ],
  );

  static const dark = AppPalette(
    background: Color(0xFF241A30),
    surface: Color(0xFF35283F),
    surfaceSoft: Color(0xFF46345A),
    hero: Color(0xFF46345A),
    primary: Color(0xFF7A4E8C),
    onPrimary: Color(0xFFFFFFFF),
    link: Color(0xFFD3B2E4),
    title: Color(0xFFE6D3F2),
    text: Color(0xFFF3ECF8),
    softText: Color(0xFFD8CBE3),
    muted: Color(0xFFC4B3D3),
    border: Color(0xFF6B5880),
    codeBackground: Color(0xFF17101F),
    tints: [
      Color(0xFF35283F),
      Color(0xFF533644),
      Color(0xFF46345A),
      Color(0xFF34473B),
      Color(0xFF30435A),
      Color(0xFF54452F),
    ],
    accents: [
      Color(0xFFD3B2E4),
      Color(0xFFF2B8CB),
      Color(0xFFD3B2E4),
      Color(0xFFBFDCC4),
      Color(0xFFB5D2EA),
      Color(0xFFF5DE9F),
    ],
  );

  @override
  AppPalette copyWith({Color? primary, Color? link, Color? background}) {
    return AppPalette(
      background: background ?? this.background,
      surface: surface,
      surfaceSoft: surfaceSoft,
      hero: hero,
      primary: primary ?? this.primary,
      onPrimary: onPrimary,
      link: link ?? this.link,
      title: title,
      text: text,
      softText: softText,
      muted: muted,
      border: border,
      codeBackground: codeBackground,
      tints: tints,
      accents: accents,
    );
  }

  @override
  AppPalette lerp(covariant ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    List<Color> mixAll(List<Color> a, List<Color> b) =>
        [for (var i = 0; i < a.length; i++) mix(a[i], b[i])];
    return AppPalette(
      background: mix(background, other.background),
      surface: mix(surface, other.surface),
      surfaceSoft: mix(surfaceSoft, other.surfaceSoft),
      hero: mix(hero, other.hero),
      primary: mix(primary, other.primary),
      onPrimary: mix(onPrimary, other.onPrimary),
      link: mix(link, other.link),
      title: mix(title, other.title),
      text: mix(text, other.text),
      softText: mix(softText, other.softText),
      muted: mix(muted, other.muted),
      border: mix(border, other.border),
      codeBackground: mix(codeBackground, other.codeBackground),
      tints: mixAll(tints, other.tints),
      accents: mixAll(accents, other.accents),
    );
  }
}

/// اختصارات للوصول إلى الثيم: context.palette و context.text
extension ThemeContext on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
  TextTheme get text => Theme.of(this).textTheme;
}
