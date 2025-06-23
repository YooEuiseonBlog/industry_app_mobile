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

  /// 출고 요청 처리
  ///
  /// [soNo]   : 주문 번호 (String)
  /// [soSeq]  : 주문 상세 Seq (int)
  /// [itemId] : 품목 ID (int)
  /// [stocks] : 출고할 재고 리스트
  ///            - 각 원소는 Map<String, dynamic> 형태로,
  ///              {'stckNo': 재고번호(int), 'qty': 출고수량(num)} 를 포함해야 함.
  ///
  /// 예시:
  /// ```dart
  /// await soService.registerOutWh(
  ///   soNo: 'SO12345',
  ///   soSeq: 1,
  ///   itemId: 9876,
  ///   stocks: [
  ///     {'stckNo': 1001, 'qty': 5},
  ///     {'stckNo': 1002, 'qty': 3},
  ///   ],
  /// );
  /// ```
  ///
  /// Throws a [DioException] if HTTP 요청에 실패합니다.
  Future<void> registerOutWh({
    required String soNo,
    required int soSeq,
    required int itemId,
    required List<Map<String, dynamic>> stocks,
  }) async {
    final payload = <String, dynamic>{
      'soNo': soNo,
      'soSeq': soSeq,
      'itemId': itemId,
      'stocks': stocks,
    };

    try {
      await _client.dio.post<void>(
        '/mobile/idst/so/out/$soNo',
        data: payload,
      );
    } on DioException catch (e) {
      debugPrint('registerOutWh error: $e');
      rethrow;
    }
  }
}
