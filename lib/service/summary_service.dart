import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:industry_app_mobile/service/dio_service.dart';

/// 자바 HomeController의 '/api/v1/mobile/home/orderHistList' 엔드포인트와 통신하는 API 서비스 클래스
class SummaryService {
  final DioCookieClient _client;

  SummaryService({DioCookieClient? client})
      : _client = client ?? DioCookieClient();

  /// 금일 수주, 금주 배송, 미배송 현황을 Map<String, int> 로 반환
  Future<Map<String, int>> getIDSTSummary() async {
    try {
      final response = await _client.dio.get('/mobile/idst/summary');
      // response.data 는 Map<String, dynamic> 형태라고 가정
      final raw = response.data as Map<String, dynamic>;
      // dynamic 값을 int 로 변환
      return raw.map((key, value) => MapEntry(key, (value as num).toInt()));
    } on DioException catch (e) {
      throw Exception('Failed to load summary: ${e.message}');
    }
  }

  Future<Map<String, int>> getIDSTPoSummary() async {
    try {
      final resp = await _client.dio
          .get<Map<String, dynamic>>('/mobile/idst/summary/po');

      final data = resp.data ?? <String, dynamic>{};
      // Map<String, dynamic> → Map<String, int> 으로 변환
      return data.map((key, value) {
        return MapEntry(key, value is int ? value : int.parse('$value'));
      });
    } on DioException catch (e) {
      debugPrint('getIDSTPoSummary error: $e');
      return <String, int>{};
    }
  }
}
