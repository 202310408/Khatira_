/// قواعد التحقق من المدخلات.
/// كل دالة تعيد رسالة الخطأ، أو null إذا كانت القيمة صحيحة.
abstract final class Validators {
  static String? required(String value, {int max = 60}) {
    final text = value.trim();
    if (text.isEmpty) return 'هذا الحقل مطلوب';
    if (text.length > max) return 'الحد الأعلى $max حرفًا';
    return null;
  }

  /// الاسم اختياري لأن التطبيق يعمل دون حساب.
  static String? userName(String value) =>
      value.trim().length > 30 ? 'الحد الأعلى 30 حرفًا' : null;

  static String? url(String value) =>
      normalizeUrl(value) == null ? 'اكتبي رابطًا صحيحًا' : null;

  /// يضيف بداية الرابط إن نقصت، ويعيد null إذا كان غير صالح.
  static String? normalizeUrl(String value) {
    final text = value.trim();
    if (text.isEmpty || text.contains(RegExp(r'\s'))) return null;
    final uri = Uri.tryParse(text.contains('://') ? text : 'https://$text');
    if (uri == null || !const {'http', 'https'}.contains(uri.scheme)) {
      return null;
    }
    final validHost = RegExp(r'^[^.]+(\.[^.]+)+$').hasMatch(uri.host);
    return validHost ? uri.toString() : null;
  }

  /// يرفض الرموز سهلة التخمين.
  static String? pin(String value) {
    if (!RegExp(r'^\d{4}$').hasMatch(value)) return 'الرمز 4 أرقام';
    if (value.split('').toSet().length == 1 ||
        '0123456789'.contains(value) ||
        '9876543210'.contains(value)) {
      return 'هذا الرمز سهل التخمين، اختاري غيره';
    }
    return null;
  }
}
