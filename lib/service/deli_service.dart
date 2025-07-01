import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:industry_app_mobile/service/dio_service.dart';
import 'package:intl/intl.dart';

class DeliService {
  final DioCookieClient _client;

  DeliService({DioCookieClient? client})
      : _client = client ?? DioCookieClient();

  Future<List<Map<String, dynamic>>> getDeliList({DateTime? deliDate}) async {
    final query = <String, dynamic>{};
    if (deliDate != null) {
      query['deliDate'] = DateFormat('yyyy-MM-dd').format(deliDate);
    }
    try {
      final Response resp = await _client.dio.get(
        '/mobile/idst/deli',
        queryParameters: query,
      );
      final rawList = resp.data as List<dynamic>;
      return rawList.cast<Map<String, dynamic>>();
    } catch (e, stack) {
      // 실패 시 빈 리스트 반환 및 로그 출력
      debugPrint('selectDeliList failed: $e');
      debugPrintStack(stackTrace: stack);
      return [];
    }
  }
}
