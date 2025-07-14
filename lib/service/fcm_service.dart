import 'package:dio/dio.dart';
import 'package:industry_app_mobile/service/dio_service.dart';

class FcmService {
  final DioCookieClient _client;

  /// [DioCookieClient] 인스턴스를 주입받아 초기화합니다.
  FcmService({DioCookieClient? dioClient})
      : _client = dioClient ?? DioCookieClient();

  /// 디바이스에 사용자 정보를 바인딩합니다.
  /// 서버의 `/fcm/device/bind` 엔드포인트를 호출합니다.
  /// 데이터를 form-data 방식으로 전송하여 URL에 파라미터가 노출되지 않도록 합니다.
  Future<Map<String, dynamic>> bindUserToDevice({
    required String deviceId,
  }) async {
    try {
      final response = await _client.dio.post(
        '/fcm/device/bind',
        data: {'deviceId': deviceId},
        options: Options(contentType: Headers.formUrlEncodedContentType),
      );
      if (response.data is! Map) {
        throw const FormatException('Invalid response format: Expected Map');
      }
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw Exception(
          'bindUserToDevice error: ${e.response?.data ?? e.message}');
    }
  }

  /// 디바이스에 바인딩된 사용자 정보를 해제합니다.
  /// 서버의 `/fcm/device/unbind` 엔드포인트를 호출합니다.
  /// 데이터를 form-data 방식으로 전송하여 URL에 파라미터가 노출되지 않도록 합니다.
  Future<Map<String, dynamic>> unbindUserFromDevice({
    required String deviceId,
  }) async {
    try {
      final response = await _client.dio.post(
        '/fcm/device/unbind',
        data: {'deviceId': deviceId},
        options: Options(contentType: Headers.formUrlEncodedContentType),
      );
      if (response.data is! Map) {
        throw const FormatException('Invalid response format: Expected Map');
      }
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw Exception(
          'unbindUserFromDevice error: ${e.response?.data ?? e.message}');
    }
  }
}
