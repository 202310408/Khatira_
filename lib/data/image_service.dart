import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../core/app_exception.dart';

typedef PickedImages = ({List<Uint8List> images, int rejected});

/// اختيار الصور من الجهاز والتأكد من صلاحيتها.
class ImageService {
  ImageService([ImagePicker? picker]) : _picker = picker ?? ImagePicker();

  static const maxBytes = 15 * 1024 * 1024;

  final ImagePicker _picker;

  /// [optimize] يصغّر الصور الكبيرة ويضغطها قبل الحفظ.
  Future<PickedImages> fromGallery({required bool optimize}) => _pick(
        () => _picker.pickMultiImage(
          maxWidth: optimize ? 1920 : null,
          maxHeight: optimize ? 1920 : null,
          imageQuality: optimize ? 85 : null,
        ),
      );

  Future<PickedImages> fromCamera({required bool optimize}) => _pick(() async {
        final photo = await _picker.pickImage(
          source: ImageSource.camera,
          maxWidth: optimize ? 1920 : null,
          maxHeight: optimize ? 1920 : null,
          imageQuality: optimize ? 85 : null,
        );
        return [if (photo != null) photo];
      });

  Future<PickedImages> _pick(Future<List<XFile>> Function() pick) async {
    try {
      final images = <Uint8List>[];
      var rejected = 0;
      for (final file in await pick()) {
        final bytes = await file.readAsBytes();
        if (await _isValid(bytes)) {
          images.add(bytes);
        } else {
          rejected++;
        }
      }
      return (images: images, rejected: rejected);
    } on PlatformException catch (error) {
      throw AppException(_message(error.code));
    } catch (_) {
      throw const AppException('تعذر فتح الصور على هذا الجهاز');
    }
  }

  static String _message(String code) => switch (code) {
        'photo_access_denied' =>
          'لا يوجد إذن للوصول إلى الصور. فعّليه من إعدادات الجهاز.',
        'camera_access_denied' ||
        'camera_access_denied_without_prompt' ||
        'camera_access_restricted' =>
          'لا يوجد إذن لاستخدام الكاميرا. فعّليه من إعدادات الجهاز.',
        'no_available_camera' => 'لا توجد كاميرا متاحة على هذا الجهاز',
        _ => 'تعذر فتح الصور، حاولي مرة أخرى',
      };

  /// نحاول فتح الصورة فعلًا، فالامتداد وحده لا يضمن أنها سليمة.
  static Future<bool> _isValid(Uint8List bytes) async {
    if (bytes.isEmpty || bytes.length > maxBytes) return false;
    try {
      final codec = await ui.instantiateImageCodec(bytes, targetWidth: 32);
      codec.dispose();
      return true;
    } catch (_) {
      return false;
    }
  }
}
