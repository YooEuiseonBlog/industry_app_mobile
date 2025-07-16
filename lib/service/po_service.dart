import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:industry_app_mobile/service/dio_service.dart';
import 'package:intl/intl.dart';

class PoService {
  final DioCookieClient _client;

  PoService({DioCookieClient? client}) : _client = client ?? DioCookieClient();

  /// industCd에 해당하는 PO 헤더 리스트를 가져옵니다.
  Future<List<Map<String, dynamic>>> selectPoList({
    DateTime? poDate,
  }) async {
    try {
      final query = <String, dynamic>{
        if (poDate != null) 'poDate': DateFormat('yyyy-MM-dd').format(poDate),
      };

      final Response<List<dynamic>> res = await _client.dio.get<List<dynamic>>(
        '/mobile/idst/po',
        queryParameters: query,
      );

      if (res.statusCode == 200 && res.data != null) {
        return res.data!.cast<Map<String, dynamic>>();
      }
      return [];
    } on DioException catch (e) {
      debugPrint(
          'selectPoList DioError: ${e.response?.statusCode} ${e.message}');
      return [];
    } catch (e) {
      debugPrint('selectPoList Unexpected error: $e');
      return [];
    }
  }

  /// industCd에 해당하는 PO 아이템 리스트를 필터와 함께 가져옵니다.
  Future<List<Map<String, dynamic>>> selectPoItemList({
    String? industNm,
    List<String>? supplyTypes,
    List<String>? mainCategories,
    double? minPrice,
    double? maxPrice,
  }) async {
    try {
      final query = <String, dynamic>{
        if (industNm != null && industNm.isNotEmpty) 'industNm': industNm,
        if (supplyTypes != null && supplyTypes.isNotEmpty)
          'supplyTypes': supplyTypes,
        if (mainCategories != null && mainCategories.isNotEmpty)
          'mainCategories': mainCategories,
        if (minPrice != null) 'minPrice': minPrice,
        if (maxPrice != null) 'maxPrice': maxPrice,
      };

      final Response<List<dynamic>> res = await _client.dio.get<List<dynamic>>(
        '/mobile/idst/po/item',
        queryParameters: query,
      );

      if (res.statusCode == 200 && res.data != null) {
        return res.data!.cast<Map<String, dynamic>>();
      }
      return [];
    } on DioException catch (e) {
      debugPrint(
          'getPoItemList DioError: ${e.response?.statusCode} ${e.message}');
      return [];
    } catch (e) {
      debugPrint('getPoItemList Unexpected error: $e');
      return [];
    }
  }

  /// 주문 정보를 서버에 제출합니다.
  Future<void> submitOrder({
    required String zipCd,
    required String addr,
    required String addrDtl,
    required DateTime deliRqstDate,
    String? memo,
    required List<Map<String, dynamic>> items,
  }) async {
    try {
      final payload = <String, dynamic>{
        'zipCd': zipCd,
        'addr': addr,
        'addrDtl': addrDtl,
        'deliRqstDate': DateFormat('yyyy-MM-dd').format(deliRqstDate),
        'memo': memo ?? '',
        'items': items,
      };

      final Response<void> res = await _client.dio.post<void>(
        '/mobile/idst/po',
        data: payload,
      );

      if (res.statusCode != 200) {
        throw Exception('발주 제출에 실패했습니다. [${res.statusCode}]');
      }
    } on DioException catch (e) {
      debugPrint(
          'submitOrder DioError: ${e.response?.statusCode} ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('submitOrder Unexpected error: $e');
      rethrow;
    }
  }
}
