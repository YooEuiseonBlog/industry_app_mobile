import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:industry_app_mobile/service/dio_service.dart';

class StckService {
  final DioCookieClient _client;

  StckService({DioCookieClient? client})
      : _client = client ?? DioCookieClient();

  /// industCd에 해당하는 PO 헤더 리스트를 가져옵니다.
  Future<List<Map<String, dynamic>>> getStckTotalList() async {
    try {
      final res = await _client.dio.get<List<dynamic>>(
        '/mobile/idst/stck',
      );

      if (res.statusCode == 200 && res.data != null) {
        return res.data!.cast<Map<String, dynamic>>();
      }
      return [];
    } on DioException catch (e) {
      debugPrint('getPoList DioError: ${e.response?.statusCode} ${e.message}');
      return [];
    } catch (e) {
      debugPrint('getPoList Unexpected error: $e');
      return [];
    }
  }
}
