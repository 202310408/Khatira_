/// خطأ له رسالة مفهومة تُعرض للمستخدمة كما هي.
class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}
