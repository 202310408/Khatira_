import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import 'app_store.dart';

/// اختصاران للوصول إلى حالة التطبيق عبر Provider.
extension StoreContext on BuildContext {
  /// داخل build: يعيد بناء الويدجت عند تغير البيانات.
  AppStore get store => watch<AppStore>();

  /// داخل الأحداث مثل onTap: قراءة دون متابعة التغييرات.
  AppStore get readStore => read<AppStore>();
}
