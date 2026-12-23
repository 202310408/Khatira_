/// صياغة الأعداد والتواريخ والأحجام بالعربية.
abstract final class ArabicFormat {
  static const _months = [
    'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
    'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
  ];

  static String _count(
    int n, {
    required String zero,
    required String one,
    required String two,
    required String few,
    required String many,
  }) {
    if (n == 0) return zero;
    if (n == 1) return one;
    if (n == 2) return two;
    final rest = n % 100;
    return rest >= 3 && rest <= 10 ? '$n $few' : '$n $many';
  }

  static String notes(int n) => _count(n,
      zero: 'لا ملاحظات',
      one: 'ملاحظة واحدة',
      two: 'ملاحظتان',
      few: 'ملاحظات',
      many: 'ملاحظة');

  static String results(int n) => _count(n,
      zero: 'لا نتائج',
      one: 'نتيجة واحدة',
      two: 'نتيجتان',
      few: 'نتائج',
      many: 'نتيجة');

  /// بصيغة تصلح بعد كلمة مثل «إضافة».
  static String attachments(int n) => _count(n,
      zero: 'مرفقات',
      one: 'مرفق واحد',
      two: 'مرفقين',
      few: 'مرفقات',
      many: 'مرفقًا');

  static String daysLeft(int n) => _count(n,
      zero: 'اليوم الأخير',
      one: 'باقي يوم',
      two: 'باقي يومان',
      few: 'أيام باقية',
      many: 'يومًا باقيًا');

  static String date(DateTime date) {
    final now = DateTime.now();
    final days = DateTime(now.year, now.month, now.day)
        .difference(DateTime(date.year, date.month, date.day))
        .inDays;
    if (days == 0) return 'اليوم';
    if (days == 1) return 'أمس';
    final base = '${date.day} ${_months[date.month - 1]}';
    return date.year == now.year ? base : '$base ${date.year}';
  }

  static String size(double megabytes) {
    if (megabytes <= 0) return '0 ميجابايت';
    if (megabytes < 1) return '${(megabytes * 1024).ceil()} كيلوبايت';
    final rounded = megabytes >= 10
        ? megabytes.toStringAsFixed(0)
        : megabytes.toStringAsFixed(1);
    return '$rounded ميجابايت';
  }

  static String greeting() {
    final hour = DateTime.now().hour;
    return hour >= 4 && hour < 12 ? 'صباح الخير' : 'مساء الخير';
  }
}
