import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:industry_app_mobile/service/dio_service.dart';

/// 자바 HomeController의 '/api/v1/mobile/home/orderHistList' 엔드포인트와 통신하는 API 서비스 클래스
class UserService {
  final DioCookieClient _client;

  UserService({DioCookieClient? client})
      : _client = client ?? DioCookieClient();

  /// POST /mobile/user
  /// 사용자 정보 업데이트
  Future<void> updateUser({
    String? userNm,
    required String phone,
    required String email,
    required String passwd,
  }) async {
    try {
      await _client.dio.post(
        '/mobile/idst/user',
        data: {
          if (userNm != null && userNm.isNotEmpty) 'userNm': userNm,
          'phone': phone,
          'email': email,
          'passwd': passwd,
        },
      );
    } on DioException catch (e) {
      debugPrint('updateCustUser Dio error: ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('updateCustUser unexpected error: $e');
      rethrow;
    }
  }
}
