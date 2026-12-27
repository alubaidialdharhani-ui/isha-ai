import 'package:flutter/services.dart';

class PlatformBridge {
  static const MethodChannel _channel = MethodChannel('com.kamal.isha/platform');

  static Future<String?> getFilesDir() async {
    try {
      return await _channel.invokeMethod<String>('getFilesDir');
    } catch (_) {
      return null;
    }
  }

  static Future<bool> saveImageToGallery({
    required Uint8List bytes,
    required String fileName,
  }) async {
    try {
      final result = await _channel.invokeMethod<bool>('saveImageToGallery', {
        'bytes': bytes,
        'fileName': fileName,
      });
      return result ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> shareText(String text, {String? subject}) async {
    try {
      final result = await _channel.invokeMethod<bool>('shareText', {
        'text': text,
        'subject': subject ?? 'إيشا للذكاء الاصطناعي',
      });
      return result ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> shareImage(String filePath, {String? text}) async {
    try {
      final result = await _channel.invokeMethod<bool>('shareImage', {
        'filePath': filePath,
        'text': text ?? 'تم إنشاء هذه الصورة بواسطة تطبيق إيشا',
      });
      return result ?? false;
    } catch (_) {
      return false;
    }
  }
}
