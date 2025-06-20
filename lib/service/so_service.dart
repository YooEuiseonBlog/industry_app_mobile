import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:industry_app_mobile/service/dio_service.dart';
import 'package:intl/intl.dart';

class SoService {
  final DioCookieClient _client;

  SoService({DioCookieClient? client}) : _client = client ?? DioCookieClient();

  Future<List<Map<String, dynamic>>> getSoList({DateTime? soDate}) async {
    final params = <String, dynamic>{};

    if (soDate != null) {
      // yyyy-MM-dd 형식으로 변환
      params['soDate'] = DateFormat('yyyy-MM-dd').format(soDate);
    }
    final res = await _client.dio.get<List<dynamic>>(
      '/mobile/idst/so',
      queryParameters: params.isEmpty ? null : params,
    );

    // 최상위 List → List<Map<String, dynamic>> 로 캐스팅
    final rawList = (res.data ?? <dynamic>[]).cast<Map<String, dynamic>>();

    // 내부 컬렉션도 한 줄로 cast 가능
    for (var so in rawList) {
      so['details'] =
          ((so['details'] as List?) ?? []).cast<Map<String, dynamic>>();
      for (var d in so['details'] as List<Map<String, dynamic>>) {
        d['deliInfo'] =
            ((d['deliInfo'] as List?) ?? []).cast<Map<String, dynamic>>();
      }
    }
    return rawList;
  }

  /// 수주확정(receipt) 처리
  /// POST /mobile/idst/so/{soNo}
  Future<void> confirmOrderReceipt({required String soNo}) async {
    try {
      await _client.dio.post('/mobile/idst/so/$soNo');
    } on DioException catch (e) {
      debugPrint('confirmOrderReceipt error: $e');
      rethrow;
    }
  }

  /// 재고 목록 조회
  /// GET /mobile/idst/stck?itemId={itemId}
  Future<List<Map<String, dynamic>>> getStckList({
    required int itemId,
  }) async {
    try {
      final res = await _client.dio.get<List<dynamic>>(
        '/mobile/idst/so/stck',
        queryParameters: {'itemId': itemId},
      );
      // 최상위 List → List<Map<String, dynamic>> 로 캐스팅
      final rawList = (res.data ?? <dynamic>[]).cast<Map<String, dynamic>>();
      return rawList;
    } on DioException catch (e) {
      debugPrint('getStckList error: $e');
      rethrow;
    }
  }
}
