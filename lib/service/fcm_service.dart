import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:industry_app_mobile/service/dio_service.dart';

class FcmApiService {
  final DioCookieClient _client;

  /// [DioCookieClient] 인스턴스를 주입받아 초기화합니다.
  FcmApiService({DioCookieClient? dioClient})
      : _client = dioClient ?? DioCookieClient();

  // ===================== 디바이스 관련 추가 기능 =====================

  /// 디바이스를 등록합니다.
  /// 서버의 `/fcm/device/register` 엔드포인트를 호출합니다.
  /// 204 No Content를 성공으로 처리합니다.
  Future<void> registerDevice({
    required String deviceId,
    required String fcmToken,
  }) async {
    try {
      final response = await _client.dio.post(
        '/fcm/device/register',
        data: {
          'deviceId': deviceId,
          'fcmToken': fcmToken,
        },
        options: Options(
          contentType: Headers.formUrlEncodedContentType,
        ),
      );

      debugPrint(
        'registerDevice → '
        'status:${response.statusCode} '
        'body:${response.data}',
      );

      // 204 No Content를 성공으로 간주
      if (response.statusCode == 204) {
        return;
      }

      // 혹시 200 OK로 바뀌어 JSON을 내려준다면, 상태만 확인하고 리턴
      if (response.statusCode == 200) {
        return;
      }

      throw Exception(
        'Unexpected status code: ${response.statusCode}',
      );
    } on DioException catch (e) {
      debugPrint(
        'DioException in registerDevice → '
        'status:${e.response?.statusCode} '
        'body:${e.response?.data} '
        'message:${e.message}',
      );
      rethrow;
    }
  }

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
