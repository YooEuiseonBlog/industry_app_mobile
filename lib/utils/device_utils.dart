import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';

/// 디바이스 고유 식별자를 반환하는 유틸리티 클래스
class DeviceUtils {
  /// OS 고유 식별자(osId)를 추출하는 static 메서드
  static Future<String?> getDeviceId() async {
    final DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();

    if (Platform.isAndroid) {
      final androidInfo = await deviceInfo.androidInfo;
      // Android의 고유 ID: androidId
      return androidInfo.id;
    } else if (Platform.isIOS) {
      final iosInfo = await deviceInfo.iosInfo;
      // iOS의 고유 ID: identifierForVendor
      return iosInfo.identifierForVendor;
    } else {
      // 지원하지 않는 플랫폼인 경우 null 반환
      return null;
    }
  }
}
